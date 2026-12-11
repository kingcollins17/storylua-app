import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/models/models.dart';

part 'comic_studio_state.freezed.dart';

/// Immutable state representing a comic currently being edited in Comic Studio.
@freezed
abstract class ComicStudioState with _$ComicStudioState {
  const factory ComicStudioState({
    /// The full story data including characters, world, arcs, chapters, and scenes.
    required StoryFull story,

    /// Ordered list of conversation messages with the story AI assistant.
    @Default(<ConversationMessageRead>[])
    List<ConversationMessageRead> conversations,

    /// Suggested follow-up actions returned by the latest AI chat response.
    @Default(<String>[]) List<String> suggestedActions,

    /// Background AI jobs returned by the latest AI chat response.
    @Default(<StoryJob>[]) List<StoryJob> activeJobs,

    /// Whether a `chatAI` request is currently in flight.
    @Default(false) bool isSendingMessage,

    /// Whether a background refresh of the story and messages is in progress.
    @Default(false) bool isRefreshing,

    /// Whether older conversation messages are currently being paginated.
    @Default(false) bool isLoadingMoreMessages,

    /// Whether a story metadata update (`PATCH /stories/{id}`) is in progress.
    @Default(false) bool isUpdatingStory,

    /// Whether a character reference image is currently being generated.
    @Default(false) bool isGeneratingReference,

    /// Whether a comic page is currently being rendered.
    @Default(false) bool isRenderingPage,

    /// Current page index for paginated conversation messages.
    @Default(1) int currentMessagesPage,

    /// Whether additional pages of conversation messages are available.
    @Default(false) bool hasMoreMessages,

    /// Transient error message from the last failed action, if any.
    String? errorMessage,
  }) = _ComicStudioState;
}

