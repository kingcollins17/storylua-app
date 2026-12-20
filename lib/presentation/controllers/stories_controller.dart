import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:storylua/core/extensions/error_extensions.dart';

import '../../core/api_client.dart';
import '../../core/models/models.dart';
import 'auth_controller.dart';

/// Riverpod [AsyncNotifier] managing the current user's list of stories.
class StoriesController extends AsyncNotifier<List<StoryBrief>> {
  @override
  Future<List<StoryBrief>> build() async {
    final user = await ref.watch(authControllerProvider.future);
    if (user == null) return const [];
    return _fetchStories();
  }

  void _set(List<StoryBrief> stories) {
    state = AsyncData(stories);
  }

  Future<List<StoryBrief>> _fetchStories({
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await ref.read(apiClientProvider).listStories(
          page: page,
          perPage: perPage,
        );
    if (response.isError || response.data == null) {
      throw Exception(response.detail ?? 'Failed to load stories.');
    }
    return response.data!.items ?? const [];
  }

  /// Refreshes the user's stories list from the backend.
  Future<void> refresh({
    VoidCallback? onSuccess,
    void Function(Object error)? onError,
  }) async {
    try {
      final user = ref.read(authControllerProvider).value;
      if (user == null) {
        _set(const []);
        onSuccess?.call();
        return;
      }

      if (!state.hasValue) {
        state = const AsyncLoading();
      }
      final stories = await _fetchStories();
      _set(stories);
      onSuccess?.call();
    } catch (error, stackTrace) {
      if (!state.hasValue) {
        state = AsyncError(error, stackTrace);
      }
      onError?.call(error.toReadableError());
    }
  }
}

/// Riverpod provider exposing the current user's [StoryBrief] list.
final storiesControllerProvider =
    AsyncNotifierProvider<StoriesController, List<StoryBrief>>(
  StoriesController.new,
  retry: (_, __) => null
);

