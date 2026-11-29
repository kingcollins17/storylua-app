import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:storylua/core/extensions/error_extensions.dart';

import '../../core/api_client.dart';
import '../../core/models/models.dart';
import 'stories_controller.dart';

/// Riverpod [AsyncNotifier] that creates a new story and stores the returned
/// `storyId` in its state.
class CreateStoryController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async => null;

  void _set(String? storyId) {
    state = AsyncData(storyId);
  }

  /// Creates a new story with [title] (defaulting to `'Untitled Story'` when
  /// blank), required [initialIdea], and [creationMode], storing the created
  /// story ID in [state].
  Future<void> createStory({
    String? title,
    required String initialIdea,
    CreationMode creationMode = CreationMode.guided,
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    if (state.isLoading) return;

    final trimmedIdea = initialIdea.trim();
    if (trimmedIdea.isEmpty) {
      onError?.call('Please enter an initial idea for your story.');
      return;
    }

    final trimmedTitle = title?.trim() ?? '';
    final effectiveTitle =
        trimmedTitle.isEmpty ? 'Untitled Story' : trimmedTitle;

    state = const AsyncLoading();
    try {
      final response = await ref.read(apiClientProvider).createStory(
            StoryCreate(
              title: effectiveTitle,
              initialIdea: trimmedIdea,
              creationMode: creationMode,
            ),
          );

      final storyId = response.data?.id;
      if (response.isError || storyId == null || storyId.isEmpty) {
        throw Exception(response.detail ?? 'Failed to create story.');
      }

      _set(storyId);
      ref.invalidate(storiesControllerProvider);
      onSuccess?.call();
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      onError?.call(error.toReadableError());
    }
  }
}

/// Riverpod provider for [CreateStoryController].
final createStoryControllerProvider =
    AsyncNotifierProvider<CreateStoryController, String?>(
  CreateStoryController.new,
);
