import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/models/models.dart';
import 'auth_controller.dart';

/// Identifier pair for fetching a single background AI job.
typedef StoryAiJobKey = ({String storyId, String jobId});

/// Default job statuses considered terminal (polling stops once reached).
const Set<String> defaultTerminalJobStatuses = <String>{
  'succeeded',
  'failed',
  'cancelled',
};

/// Fetches the current state of a single background AI job for a story.
final storyAiJobProvider =
    FutureProvider.autoDispose.family<AIJobRead, StoryAiJobKey>(
  (Ref ref, StoryAiJobKey key) async {
    final user = await ref.watch(authControllerProvider.future);
    if (user == null) {
      throw Exception('Please sign in to check AI job status.');
    }

    final response = await ref
        .read(apiClientProvider)
        .getStoryAiJob(key.storyId, key.jobId);

    if (response.isError || response.data == null) {
      throw Exception(response.detail ?? 'Failed to fetch AI job.');
    }

    return response.data!;
  },
);

/// Customizable configuration for polling a background AI job via
/// [storyAiJobPollingProvider].
@immutable
class StoryAiJobPollingConfig {
  const StoryAiJobPollingConfig({
    required this.storyId,
    required this.jobId,
    this.pollInterval = const Duration(minutes: 1),
    this.maxAttempts,
    this.terminalStatuses = defaultTerminalJobStatuses,
    this.stopOnError = true,
    this.emitUnchanged = false,
  });

  /// ID of the story that owns the background job.
  final String storyId;

  /// ID of the background AI job to poll.
  final String jobId;

  /// Delay between consecutive poll requests.
  final Duration pollInterval;

  /// Optional maximum number of poll attempts before stopping.
  /// When `null`, polling continues until a terminal status is reached.
  final int? maxAttempts;

  /// Lowercase job status values that end polling once observed.
  final Set<String> terminalStatuses;

  /// Whether an API error immediately terminates the polling stream.
  /// When `false`, transient errors are swallowed and polling retries until
  /// [maxAttempts] or disposal.
  final bool stopOnError;

  /// Whether to emit identical consecutive snapshots on every poll tick.
  /// When `false`, only the initial snapshot and snapshots whose `status` or
  /// `updatedAt` changed are emitted.
  final bool emitUnchanged;

  StoryAiJobPollingConfig copyWith({
    String? storyId,
    String? jobId,
    Duration? pollInterval,
    int? maxAttempts,
    Set<String>? terminalStatuses,
    bool? stopOnError,
    bool? emitUnchanged,
  }) {
    return StoryAiJobPollingConfig(
      storyId: storyId ?? this.storyId,
      jobId: jobId ?? this.jobId,
      pollInterval: pollInterval ?? this.pollInterval,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      terminalStatuses: terminalStatuses ?? this.terminalStatuses,
      stopOnError: stopOnError ?? this.stopOnError,
      emitUnchanged: emitUnchanged ?? this.emitUnchanged,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StoryAiJobPollingConfig &&
        other.storyId == storyId &&
        other.jobId == jobId &&
        other.pollInterval == pollInterval &&
        other.maxAttempts == maxAttempts &&
        setEquals(other.terminalStatuses, terminalStatuses) &&
        other.stopOnError == stopOnError &&
        other.emitUnchanged == emitUnchanged;
  }

  @override
  int get hashCode => Object.hash(
        storyId,
        jobId,
        pollInterval,
        maxAttempts,
        Object.hashAllUnordered(terminalStatuses),
        stopOnError,
        emitUnchanged,
      );
}

/// Polls a background AI job at [StoryAiJobPollingConfig.pollInterval] until a
/// terminal status is reached, [StoryAiJobPollingConfig.maxAttempts] is
/// exhausted, or the provider is disposed.
final storyAiJobPollingProvider =
    StreamProvider.autoDispose.family<AIJobRead, StoryAiJobPollingConfig>(
  (Ref ref, StoryAiJobPollingConfig config) async* {
    var cancelled = false;
    ref.onDispose(() => cancelled = true);

    final api = ref.read(apiClientProvider);
    AIJobRead? lastEmitted;
    var attempts = 0;

    while (!cancelled) {
      if (config.maxAttempts != null && attempts >= config.maxAttempts!) {
        break;
      }
      attempts++;

      AIJobRead? job;
      try {
        final response = await api.getStoryAiJob(config.storyId, config.jobId);
        if (response.isError || response.data == null) {
          throw Exception(response.detail ?? 'Failed to fetch AI job.');
        }
        job = response.data!;
      } catch (_) {
        if (config.stopOnError) rethrow;
      }

      if (cancelled) break;

      if (job != null) {
        final hasChanged = lastEmitted == null ||
            lastEmitted.status != job.status ||
            lastEmitted.updatedAt != job.updatedAt;

        if (config.emitUnchanged || hasChanged) {
          lastEmitted = job;
          yield job;
        }

        final status = job.status?.toLowerCase();
        if (status != null && config.terminalStatuses.contains(status)) {
          break;
        }
      }

      if (config.maxAttempts != null && attempts >= config.maxAttempts!) {
        break;
      }

      await Future<void>.delayed(config.pollInterval);
    }
  },
);

