import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:storylua/core/extensions/error_extensions.dart';

import '../../core/api_client.dart';
import '../../core/models/models.dart';
import 'auth_controller.dart';
import 'comic_studio_state.dart';
import 'stories_controller.dart';

/// Riverpod [AsyncNotifier] managing the active comic studio session for a
/// given [storyId], including story data, AI conversation history, and action
/// loading states.
class ComicStudioController extends AsyncNotifier<ComicStudioState> {
  ComicStudioController(this.storyId);

  /// The ID of the story being edited in Comic Studio.
  final String storyId;

  static const _messagesPerPage = 30;

  @override
  Future<ComicStudioState> build() async {
    final user = await ref.watch(authControllerProvider.future);
    if (user == null) {
      throw Exception('Please sign in to access Comic Studio.');
    }
    return _fetchInitialState();
  }

  void _set(ComicStudioState value) {
    state = AsyncData(value);
  }

  Future<ComicStudioState> _fetchInitialState() async {
    final api = ref.read(apiClientProvider);
    final (storyResponse, messagesResponse) = await (
      api.getStory(storyId),
      api.listStoryMessages(storyId, page: 1, perPage: _messagesPerPage),
    ).wait;

    final story = _requireData(
      storyResponse,
      fallbackMessage: 'Failed to load story.',
    );
    final messagesPage = _requireData(
      messagesResponse,
      fallbackMessage: 'Failed to load conversation messages.',
    );

    final page = messagesPage.page ?? 1;
    final totalPages = messagesPage.totalPages ?? 1;

    return ComicStudioState(
      story: story,
      conversations: messagesPage.items ?? const [],
      currentMessagesPage: page,
      hasMoreMessages: page < totalPages,
    );
  }

  /// Reloads the story and the first page of conversation messages without
  /// replacing the current UI state with a full-screen loading spinner.
  Future<void> refresh({
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final current = state.value;
    if (current == null) {
      state = const AsyncLoading();
      try {
        _set(await _fetchInitialState());
        onSuccess?.call();
      } catch (error, stackTrace) {
        state = AsyncError(error, stackTrace);
        onError?.call(error.toReadableError());
      }
      return;
    }

    if (current.isRefreshing) return;

    _set(current.copyWith(isRefreshing: true, errorMessage: null));

    try {
      await _refreshFromServer(current);
      onSuccess?.call();
    } catch (error) {
      final readable = error.toReadableError();
      _set(current.copyWith(isRefreshing: false, errorMessage: readable));
      onError?.call(readable);
    }
  }

  Future<void> _refreshFromServer(ComicStudioState current) async {
    final fresh = await _fetchInitialState();
    _set(
      fresh.copyWith(
        suggestedActions: current.suggestedActions,
        activeJobs: current.activeJobs,
        isSendingMessage: current.isSendingMessage,
        isUpdatingStory: current.isUpdatingStory,
        isGeneratingReference: current.isGeneratingReference,
        isRenderingPage: current.isRenderingPage,
      ),
    );
  }

  /// Sends a message to the story AI agent, optimistically appending the user
  /// message and updating the story + assistant reply when the response arrives.
  Future<void> chatAI({
    required String message,
    CreationMode? mode,
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final trimmed = message.trim();
    final current = state.value;
    if (trimmed.isEmpty || current == null || current.isSendingMessage) {
      return;
    }

    final optimisticUserMessage = ConversationMessageRead(
      role: ConversationRole.user,
      messageType: MessageType.text,
      content: trimmed,
      createdAt: DateTime.now(),
    );

    _set(
      current.copyWith(
        conversations: [...current.conversations, optimisticUserMessage],
        isSendingMessage: true,
        errorMessage: null,
      ),
    );

    try {
      final response = await ref.read(apiClientProvider).chatWithStoryAi(
            storyId,
            StoryChatRequest(
              message: trimmed,
              mode: mode ?? current.story.creationMode,
            ),
          );

      final chatResponse = _requireData(
        response,
        fallbackMessage: 'Failed to get AI response.',
      );

      final updatedConversations = [
        ...current.conversations,
        optimisticUserMessage,
        if (chatResponse.reply != null && chatResponse.reply!.isNotEmpty)
          ConversationMessageRead(
            role: ConversationRole.assistant,
            messageType: MessageType.text,
            content: chatResponse.reply,
            createdAt: DateTime.now(),
          ),
      ];

      final latest = state.value ?? current;
      _set(
        latest.copyWith(
          story: chatResponse.story ?? latest.story,
          conversations: updatedConversations,
          suggestedActions: chatResponse.suggestedActions ?? const <String>[],
          activeJobs: chatResponse.jobs ?? const <StoryJob>[],
          isSendingMessage: false,
          errorMessage: null,
        ),
      );
      onSuccess?.call();
    } catch (error) {
      final readable = error.toReadableError();
      _set(
        current.copyWith(
          isSendingMessage: false,
          errorMessage: readable,
        ),
      );
      onError?.call(readable);
    }
  }

  /// Loads the next page of conversation messages when pagination is available.
  Future<void> loadMoreMessages({
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final current = state.value;
    if (current == null ||
        current.isLoadingMoreMessages ||
        !current.hasMoreMessages) {
      return;
    }

    _set(current.copyWith(isLoadingMoreMessages: true, errorMessage: null));

    try {
      final nextPage = current.currentMessagesPage + 1;
      final response = await ref.read(apiClientProvider).listStoryMessages(
            storyId,
            page: nextPage,
            perPage: _messagesPerPage,
          );

      final data = _requireData(
        response,
        fallbackMessage: 'Failed to load more messages.',
      );

      final incoming = data.items ?? const <ConversationMessageRead>[];
      final page = data.page ?? nextPage;
      final totalPages = data.totalPages ?? page;

      final latest = state.value ?? current;
      _set(
        latest.copyWith(
          conversations: [...latest.conversations, ...incoming],
          currentMessagesPage: page,
          hasMoreMessages: page < totalPages,
          isLoadingMoreMessages: false,
          errorMessage: null,
        ),
      );
      onSuccess?.call();
    } catch (error) {
      final readable = error.toReadableError();
      final latest = state.value ?? current;
      _set(
        latest.copyWith(
          isLoadingMoreMessages: false,
          errorMessage: readable,
        ),
      );
      onError?.call(readable);
    }
  }

  /// Partially updates story metadata and syncs the updated [StoryFull] into state.
  Future<void> updateStory(
    StoryUpdate request, {
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final current = state.value;
    if (current == null || current.isUpdatingStory) return;

    try {
      await _runStateAction(
        current: current,
        setBusy: (s, busy) => s.copyWith(isUpdatingStory: busy),
        action: () async {
          final response =
              await ref.read(apiClientProvider).updateStory(storyId, request);
          return _requireData(
            response,
            fallbackMessage: 'Failed to update story.',
          );
        },
        applyResult: (s, updatedStory) => s.copyWith(story: updatedStory),
      );
      onSuccess?.call();
    } catch (error) {
      onError?.call(error.toReadableError());
    }
  }

  /// Generates a character reference image and refreshes the story state.
  Future<void> generateCharacterReference({
    required String characterId,
    CharacterReferenceGenerateRequest request =
        const CharacterReferenceGenerateRequest(),
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final current = state.value;
    if (current == null || current.isGeneratingReference) return;

    try {
      await _runStateAction(
        current: current,
        setBusy: (s, busy) => s.copyWith(isGeneratingReference: busy),
        action: () async {
          final response = await ref
              .read(apiClientProvider)
              .generateCharacterReference(storyId, characterId, request);
          return _requireData(
            response,
            fallbackMessage: 'Failed to generate character reference.',
          );
        },
      );
      await _refreshFromServer(state.value ?? current);
      onSuccess?.call();
    } catch (error) {
      onError?.call(error.toReadableError());
    }
  }

  /// Renders a comic page for [sceneId] and refreshes the story state.
  Future<void> renderComicPage({
    required String sceneId,
    ComicPageRenderRequest request = const ComicPageRenderRequest(),
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final current = state.value;
    if (current == null || current.isRenderingPage) return;

    try {
      await _runStateAction(
        current: current,
        setBusy: (s, busy) => s.copyWith(isRenderingPage: busy),
        action: () async {
          final response = await ref
              .read(apiClientProvider)
              .renderComicPage(storyId, sceneId, request);
          return _requireData(
            response,
            fallbackMessage: 'Failed to render comic page.',
          );
        },
      );
      await _refreshFromServer(state.value ?? current);
      onSuccess?.call();
    } catch (error) {
      onError?.call(error.toReadableError());
    }
  }

  /// Deletes a character from the story and refreshes the story state.
  Future<void> deleteCharacter({
    required String characterId,
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final current = state.value;
    if (current == null || current.isRefreshing) return;

    try {
      await _runStateAction<void>(
        current: current,
        setBusy: (s, busy) => s.copyWith(isRefreshing: busy),
        action: () async {
          final response = await ref
              .read(apiClientProvider)
              .deleteCharacter(storyId, characterId);
          if (response.isError) {
            throw Exception(response.detail ?? 'Failed to delete character.');
          }
        },
      );
      await _refreshFromServer(state.value ?? current);
      onSuccess?.call();
    } catch (error) {
      onError?.call(error.toReadableError());
    }
  }

  /// Deletes a scene from the story and refreshes the story state.
  Future<void> deleteScene({
    required String sceneId,
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final current = state.value;
    if (current == null || current.isRefreshing) return;

    try {
      await _runStateAction<void>(
        current: current,
        setBusy: (s, busy) => s.copyWith(isRefreshing: busy),
        action: () async {
          final response =
              await ref.read(apiClientProvider).deleteScene(storyId, sceneId);
          if (response.isError) {
            throw Exception(response.detail ?? 'Failed to delete scene.');
          }
        },
      );
      await _refreshFromServer(state.value ?? current);
      onSuccess?.call();
    } catch (error) {
      onError?.call(error.toReadableError());
    }
  }

  /// Deletes the current story and invalidates [storiesControllerProvider].
  Future<void> deleteStory({
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    final current = state.value;
    if (current == null || current.isRefreshing) return;

    try {
      await _runStateAction<void>(
        current: current,
        setBusy: (s, busy) => s.copyWith(isRefreshing: busy),
        action: () async {
          final response =
              await ref.read(apiClientProvider).deleteStory(storyId);
          if (response.isError) {
            throw Exception(response.detail ?? 'Failed to delete story.');
          }
        },
      );
      ref.invalidate(storiesControllerProvider);
      onSuccess?.call();
    } catch (error) {
      onError?.call(error.toReadableError());
    }
  }

  /// Removes a background job from [ComicStudioState.activeJobs].
  void dismissJob(String jobId) {
    final current = state.value;
    if (current == null || current.activeJobs.isEmpty) return;
    _set(
      current.copyWith(
        activeJobs: current.activeJobs
            .where((job) => job.jobId != jobId)
            .toList(growable: false),
      ),
    );
  }

  /// Clears any transient [ComicStudioState.errorMessage].
  void clearError() {
    final current = state.value;
    if (current == null || current.errorMessage == null) return;
    _set(current.copyWith(errorMessage: null));
  }

  Future<T> _runStateAction<T>({
    required ComicStudioState current,
    required ComicStudioState Function(ComicStudioState s, bool busy) setBusy,
    required Future<T> Function() action,
    ComicStudioState Function(ComicStudioState s, T result)? applyResult,
  }) async {
    _set(setBusy(current, true).copyWith(errorMessage: null));

    try {
      final result = await action();
      final latest = state.value ?? current;
      final next = applyResult != null ? applyResult(latest, result) : latest;
      _set(setBusy(next, false).copyWith(errorMessage: null));
      return result;
    } catch (error) {
      final readable = error.toReadableError();
      final latest = state.value ?? current;
      _set(setBusy(latest, false).copyWith(errorMessage: readable));
      rethrow;
    }
  }

  T _requireData<T>(
    BaseResponse<T> response, {
    required String fallbackMessage,
  }) {
    if (response.isError || response.data == null) {
      throw Exception(response.detail ?? fallbackMessage);
    }
    return response.data as T;
  }
}

/// Riverpod family provider for [ComicStudioController], keyed by `storyId`.
final comicStudioControllerProvider = AsyncNotifierProvider.family<
    ComicStudioController,
    ComicStudioState,
    String>(
  ComicStudioController.new,
);
