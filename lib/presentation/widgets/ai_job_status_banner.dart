import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design/design.dart';
import '../../core/models/models.dart';
import '../controllers/story_ai_job_providers.dart';

/// Reusable Riverpod-connected banner that polls a background AI job via
/// [storyAiJobPollingProvider] and renders its live status using the app's
/// comic-book design system.
class StoryAiJobBanner extends ConsumerStatefulWidget {
  const StoryAiJobBanner({
    super.key,
    required this.storyId,
    required this.jobId,
    this.initialJobType,
    this.initialStatus,
    this.customLabel,
    this.pollInterval = const Duration(minutes: 1),
    this.maxAttempts,
    this.terminalStatuses = defaultTerminalJobStatuses,
    this.stopOnError = true,
    this.emitUnchanged = false,
    this.autoDismissDelay = const Duration(seconds: 2),
    this.compact = false,
    this.onCompleted,
    this.onFailed,
    this.onDismiss,
    this.onTap,
  });

  /// ID of the story that owns the background AI job.
  final String storyId;

  /// ID of the background AI job to poll.
  final String jobId;

  /// Optional initial `job_type` shown before the first poll completes.
  final String? initialJobType;

  /// Optional initial `status` shown before the first poll completes.
  final String? initialStatus;

  /// Optional override for the primary job title label.
  final String? customLabel;

  /// Delay between consecutive poll requests.
  final Duration pollInterval;

  /// Optional maximum number of poll attempts before stopping.
  final int? maxAttempts;

  /// Lowercase job status values that end polling once observed.
  final Set<String> terminalStatuses;

  /// Whether an API error stops polling immediately.
  final bool stopOnError;

  /// Whether to emit identical consecutive snapshots on every poll tick.
  final bool emitUnchanged;

  /// If non-null and [onDismiss] is provided, automatically invokes [onDismiss]
  /// after this delay once the job reaches `succeeded`.
  final Duration? autoDismissDelay;

  /// Uses tighter vertical padding when `true`.
  final bool compact;

  /// Called once when the job reaches `succeeded`.
  final void Function(AIJobRead job)? onCompleted;

  /// Called once when the job reaches `failed` or `cancelled`.
  final void Function(AIJobRead job)? onFailed;

  /// Called when the user taps dismiss or [autoDismissDelay] elapses.
  final VoidCallback? onDismiss;

  /// Called when the user taps the banner after a job snapshot is available.
  final void Function(AIJobRead job)? onTap;

  @override
  ConsumerState<StoryAiJobBanner> createState() => _StoryAiJobBannerState();
}

class _StoryAiJobBannerState extends ConsumerState<StoryAiJobBanner> {
  String? _handledTerminalStatus;
  Timer? _autoDismissTimer;

  StoryAiJobPollingConfig get _config => StoryAiJobPollingConfig(
        storyId: widget.storyId,
        jobId: widget.jobId,
        pollInterval: widget.pollInterval,
        maxAttempts: widget.maxAttempts,
        terminalStatuses: widget.terminalStatuses,
        stopOnError: widget.stopOnError,
        emitUnchanged: widget.emitUnchanged,
      );

  @override
  void didUpdateWidget(covariant StoryAiJobBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.jobId != widget.jobId ||
        oldWidget.storyId != widget.storyId) {
      _handledTerminalStatus = null;
      _autoDismissTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }

  void _handleJobUpdate(AIJobRead job) {
    final status = job.status?.toLowerCase();
    if (status == null || status == _handledTerminalStatus) return;

    if (status == 'succeeded') {
      _handledTerminalStatus = status;
      widget.onCompleted?.call(job);
      final delay = widget.autoDismissDelay;
      if (delay != null && widget.onDismiss != null) {
        _autoDismissTimer?.cancel();
        _autoDismissTimer = Timer(delay, () {
          if (mounted) widget.onDismiss?.call();
        });
      }
    } else if (status == 'failed' || status == 'cancelled') {
      _handledTerminalStatus = status;
      widget.onFailed?.call(job);
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = _config;

    ref.listen<AsyncValue<AIJobRead>>(
      storyAiJobPollingProvider(config),
      (_, next) {
        final job = next.value;
        if (job != null) {
          _handleJobUpdate(job);
        }
      },
    );

    final asyncJob = ref.watch(storyAiJobPollingProvider(config));
    final job = asyncJob.value;

    final jobType = job?.jobType ?? widget.initialJobType;
    final status = job?.status ?? widget.initialStatus ?? 'queued';
    final errorMessage = job?.errorMessage ??
        (asyncJob.hasError ? asyncJob.error.toString() : null);

    return AiJobStatusCard(
      jobType: jobType,
      status: status,
      errorMessage: errorMessage,
      customLabel: widget.customLabel,
      compact: widget.compact,
      onTap: job != null && widget.onTap != null
          ? () => widget.onTap!(job)
          : null,
      onDismiss: widget.onDismiss,
    );
  }
}

/// Encloses a list of [StoryJob] items, polls their live statuses via
/// [storyAiJobPollingProvider], and collapses multiple queued/active items into
/// a single summary banner when `jobs.length > collapseThreshold`.
///
/// Tapping the collapsed banner opens a modal bottom sheet displaying the live
/// details of every queued job.
class StoryAiJobQueueBanner extends ConsumerStatefulWidget {
  const StoryAiJobQueueBanner({
    super.key,
    required this.storyId,
    required this.jobs,
    this.collapseThreshold = 1,
    this.pollInterval = const Duration(minutes: 1),
    this.maxAttempts,
    this.terminalStatuses = defaultTerminalJobStatuses,
    this.stopOnError = true,
    this.emitUnchanged = false,
    this.autoDismissDelay = const Duration(seconds: 2),
    this.compact = false,
    this.onJobCompleted,
    this.onJobFailed,
    this.onDismissJob,
  });

  /// ID of the story that owns the background AI jobs.
  final String storyId;

  /// List of background jobs to track and display.
  final List<StoryJob> jobs;

  /// Maximum number of jobs shown inline before collapsing into a summary card.
  final int collapseThreshold;

  /// Delay between consecutive poll requests for each job.
  final Duration pollInterval;

  /// Optional maximum number of poll attempts per job before stopping.
  final int? maxAttempts;

  /// Lowercase job status values that end polling once observed.
  final Set<String> terminalStatuses;

  /// Whether an API error stops polling immediately.
  final bool stopOnError;

  /// Whether to emit identical consecutive snapshots on every poll tick.
  final bool emitUnchanged;

  /// If non-null and [onDismissJob] is provided, automatically invokes
  /// [onDismissJob] after this delay once a job reaches `succeeded`.
  final Duration? autoDismissDelay;

  /// Uses tighter vertical padding when `true`.
  final bool compact;

  /// Called once per job when it reaches `succeeded`.
  final void Function(AIJobRead job)? onJobCompleted;

  /// Called once per job when it reaches `failed` or `cancelled`.
  final void Function(AIJobRead job)? onJobFailed;

  /// Called when a job is dismissed manually or via [autoDismissDelay].
  final void Function(String jobId)? onDismissJob;

  @override
  ConsumerState<StoryAiJobQueueBanner> createState() =>
      _StoryAiJobQueueBannerState();
}

class _StoryAiJobQueueBannerState extends ConsumerState<StoryAiJobQueueBanner> {
  final Map<String, String> _handledTerminalStatuses = <String, String>{};
  final Map<String, Timer> _autoDismissTimers = <String, Timer>{};
  late final ValueNotifier<List<StoryJob>> _jobsNotifier;

  List<StoryJob> get _validJobs => widget.jobs
      .where((StoryJob job) => job.jobId != null && job.jobId!.isNotEmpty)
      .toList(growable: false);

  @override
  void initState() {
    super.initState();
    _jobsNotifier = ValueNotifier<List<StoryJob>>(_validJobs);
  }

  @override
  void didUpdateWidget(covariant StoryAiJobQueueBanner oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.storyId != widget.storyId) {
      _handledTerminalStatuses.clear();
      for (final Timer timer in _autoDismissTimers.values) {
        timer.cancel();
      }
      _autoDismissTimers.clear();
    } else {
      final Set<String> activeIds = _validJobs
          .map((StoryJob job) => job.jobId!)
          .toSet();
      _handledTerminalStatuses.removeWhere(
        (String id, _) => !activeIds.contains(id),
      );
      final List<String> removedTimerIds = _autoDismissTimers.keys
          .where((String id) => !activeIds.contains(id))
          .toList(growable: false);
      for (final String id in removedTimerIds) {
        _autoDismissTimers.remove(id)?.cancel();
      }
    }

    _jobsNotifier.value = _validJobs;
  }

  @override
  void dispose() {
    for (final Timer timer in _autoDismissTimers.values) {
      timer.cancel();
    }
    _autoDismissTimers.clear();
    _jobsNotifier.dispose();
    super.dispose();
  }

  StoryAiJobPollingConfig _configFor(String jobId) => StoryAiJobPollingConfig(
        storyId: widget.storyId,
        jobId: jobId,
        pollInterval: widget.pollInterval,
        maxAttempts: widget.maxAttempts,
        terminalStatuses: widget.terminalStatuses,
        stopOnError: widget.stopOnError,
        emitUnchanged: widget.emitUnchanged,
      );

  void _handleJobUpdate(String jobId, AIJobRead job) {
    final String? status = job.status?.toLowerCase();
    if (status == null || status == _handledTerminalStatuses[jobId]) return;

    if (status == 'succeeded') {
      _handledTerminalStatuses[jobId] = status;
      widget.onJobCompleted?.call(job);
      final Duration? delay = widget.autoDismissDelay;
      if (delay != null && widget.onDismissJob != null) {
        _autoDismissTimers[jobId]?.cancel();
        _autoDismissTimers[jobId] = Timer(delay, () {
          if (mounted) {
            widget.onDismissJob?.call(jobId);
          }
        });
      }
    } else if (status == 'failed' || status == 'cancelled') {
      _handledTerminalStatuses[jobId] = status;
      widget.onJobFailed?.call(job);
    }
  }

  void _openQueueSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StoryAiJobQueueSheet(
        jobsNotifier: _jobsNotifier,
        configBuilder: _configFor,
        onDismissJob: widget.onDismissJob,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<StoryJob> validJobs = _validJobs;
    if (validJobs.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<({StoryJob job, AsyncValue<AIJobRead> asyncJob})> entries =
        <({StoryJob job, AsyncValue<AIJobRead> asyncJob})>[];

    for (final StoryJob job in validJobs) {
      final String jobId = job.jobId!;
      final StoryAiJobPollingConfig config = _configFor(jobId);

      ref.listen<AsyncValue<AIJobRead>>(
        storyAiJobPollingProvider(config),
        (_, AsyncValue<AIJobRead> next) {
          final AIJobRead? updated = next.value;
          if (updated != null) {
            _handleJobUpdate(jobId, updated);
          }
        },
      );

      final AsyncValue<AIJobRead> asyncJob =
          ref.watch(storyAiJobPollingProvider(config));
      entries.add((job: job, asyncJob: asyncJob));
    }

    if (entries.length <= widget.collapseThreshold) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < entries.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 8),
            _buildSingleCard(context, entries[i]),
          ],
        ],
      );
    }

    return _buildCollapsedSummaryCard(context, entries);
  }

  Widget _buildSingleCard(
    BuildContext context,
    ({StoryJob job, AsyncValue<AIJobRead> asyncJob}) entry,
  ) {
    final AIJobRead? liveJob = entry.asyncJob.value;
    final String? jobType = liveJob?.jobType ?? entry.job.jobType;
    final String status = liveJob?.status ?? entry.job.status ?? 'queued';
    final String? errorMessage = liveJob?.errorMessage ??
        (entry.asyncJob.hasError ? entry.asyncJob.error.toString() : null);

    return AiJobStatusCard(
      key: ValueKey<String>(entry.job.jobId!),
      jobType: jobType,
      status: status,
      errorMessage: errorMessage,
      compact: widget.compact,
      onTap: () => _openQueueSheet(context),
      onDismiss: widget.onDismissJob != null
          ? () => widget.onDismissJob!(entry.job.jobId!)
          : null,
    );
  }

  Widget _buildCollapsedSummaryCard(
    BuildContext context,
    List<({StoryJob job, AsyncValue<AIJobRead> asyncJob})> entries,
  ) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    int queuedCount = 0;
    int runningCount = 0;
    int failedCount = 0;
    int succeededCount = 0;
    final Set<String> jobTypes = <String>{};

    for (final ({StoryJob job, AsyncValue<AIJobRead> asyncJob}) entry
        in entries) {
      final AIJobRead? liveJob = entry.asyncJob.value;
      final String? type = liveJob?.jobType ?? entry.job.jobType;
      if (type != null && type.isNotEmpty) {
        jobTypes.add(type);
      }

      final String status =
          (liveJob?.status ?? entry.job.status ?? 'queued').toLowerCase();
      switch (status) {
        case 'running':
          runningCount++;
        case 'failed':
        case 'cancelled':
          failedCount++;
        case 'succeeded':
          succeededCount++;
        default:
          queuedCount++;
      }
    }

    final int total = entries.length;
    final int activeCount = runningCount + queuedCount;

    final (Color accentColor, Color foregroundColor, String badgeLabel) =
        switch ((runningCount > 0, failedCount > 0, activeCount > 0)) {
      (true, _, _) => (
          colorScheme.tertiary,
          colorScheme.onTertiary,
          '$activeCount ACTIVE',
        ),
      (false, true, false) => (
          colorScheme.error,
          colorScheme.onError,
          '$failedCount FAILED',
        ),
      (false, _, true) => (
          AppColors.comicTeal,
          colorScheme.onPrimary,
          '$queuedCount QUEUED',
        ),
      _ => (
          AppColors.success,
          colorScheme.onPrimary,
          '$succeededCount DONE',
        ),
    };

    final String title;
    if (runningCount > 0 && queuedCount > 0) {
      title = 'Running $runningCount of $total AI tasks';
    } else if (runningCount > 0) {
      title = '$runningCount AI ${runningCount == 1 ? 'task' : 'tasks'} running';
    } else if (queuedCount > 0) {
      title = '$queuedCount AI ${queuedCount == 1 ? 'task' : 'tasks'} queued';
    } else if (failedCount > 0) {
      title = '$failedCount AI ${failedCount == 1 ? 'task' : 'tasks'} failed';
    } else {
      title = '$total AI tasks complete';
    }

    String subtitle = 'Tap to view all $total tasks';
    if (jobTypes.length == 1) {
      final _JobVisualMeta sampleMeta = _JobVisualMeta.from(
        colorScheme: colorScheme,
        jobType: jobTypes.first,
        status: runningCount > 0 ? 'running' : 'queued',
        customLabel: null,
        errorMessage: null,
      );
      subtitle = '${sampleMeta.label} • Tap to view queue';
    } else if (failedCount > 0 && activeCount > 0) {
      subtitle = '$failedCount failed • Tap to view queue';
    }

    final IconData leadingIcon = failedCount > 0 && runningCount == 0
        ? Icons.error_outline_rounded
        : Icons.layers_rounded;

    return ComicPanel(
      onTap: () => _openQueueSheet(context),
      color: colorScheme.surfaceContainerHighest,
      padding: EdgeInsets.zero,
      borderWidth: AppTheme.borderWidth,
      shadowOffset: const Offset(2, 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: widget.compact ? 8 : 10,
            ),
            child: Row(
              children: <Widget>[
                _StatusLeadingIcon(
                  icon: leadingIcon,
                  accentColor: accentColor,
                  iconColor: foregroundColor,
                  borderColor: colorScheme.outline,
                  isRunning: runningCount > 0,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: failedCount > 0 && activeCount == 0
                              ? colorScheme.error
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ComicRibbonTag(
                  label: badgeLabel,
                  backgroundColor: accentColor,
                  foregroundColor: foregroundColor,
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          if (activeCount > 0)
            LinearProgressIndicator(
              minHeight: 3,
              backgroundColor: colorScheme.outlineVariant,
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
        ],
      ),
    );
  }
}

class _StoryAiJobQueueSheet extends StatelessWidget {
  const _StoryAiJobQueueSheet({
    required this.jobsNotifier,
    required this.configBuilder,
    this.onDismissJob,
  });

  final ValueNotifier<List<StoryJob>> jobsNotifier;
  final StoryAiJobPollingConfig Function(String jobId) configBuilder;
  final void Function(String jobId)? onDismissJob;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? AppColors.noirBackground : AppColors.paperBackground;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(color: borderColor, width: 2.5),
          left: BorderSide(color: borderColor, width: 2.5),
          right: BorderSide(color: borderColor, width: 2.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: ValueListenableBuilder<List<StoryJob>>(
          valueListenable: jobsNotifier,
          builder: (BuildContext context, List<StoryJob> jobs, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'AI Task Queue',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    ComicRibbonTag(
                      label:
                          '${jobs.length} ${jobs.length == 1 ? 'TASK' : 'TASKS'}',
                      backgroundColor: AppColors.comicTeal,
                    ),
                    const SizedBox(width: 8),
                    ComicPressable(
                      onTap: () => Navigator.of(context).pop(),
                      shadowOffset: const Offset(2, 2),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (jobs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'All queued tasks have finished.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: jobs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (BuildContext context, int index) {
                        final StoryJob job = jobs[index];
                        final String jobId = job.jobId!;
                        return _QueueSheetJobItem(
                          key: ValueKey<String>(jobId),
                          job: job,
                          config: configBuilder(jobId),
                          onDismiss: onDismissJob != null
                              ? () => onDismissJob!(jobId)
                              : null,
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QueueSheetJobItem extends ConsumerWidget {
  const _QueueSheetJobItem({
    super.key,
    required this.job,
    required this.config,
    this.onDismiss,
  });

  final StoryJob job;
  final StoryAiJobPollingConfig config;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AIJobRead> asyncJob =
        ref.watch(storyAiJobPollingProvider(config));
    final AIJobRead? liveJob = asyncJob.value;

    final String? jobType = liveJob?.jobType ?? job.jobType;
    final String status = liveJob?.status ?? job.status ?? 'queued';
    final String? errorMessage = liveJob?.errorMessage ??
        (asyncJob.hasError ? asyncJob.error.toString() : null);

    return AiJobStatusCard(
      jobType: jobType,
      status: status,
      errorMessage: errorMessage,
      onDismiss: onDismiss,
    );
  }
}

/// Pure presentational comic-styled card for displaying an AI background job's
/// current status, label, progress indicator, and optional dismiss/tap actions.
class AiJobStatusCard extends StatelessWidget {
  const AiJobStatusCard({
    super.key,
    required this.jobType,
    required this.status,
    this.errorMessage,
    this.customLabel,
    this.trailing,
    this.compact = false,
    this.onTap,
    this.onDismiss,
  });

  final String? jobType;
  final String? status;
  final String? errorMessage;
  final String? customLabel;
  final Widget? trailing;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final normalizedStatus = (status ?? 'queued').toLowerCase();

    final meta = _JobVisualMeta.from(
      colorScheme: colorScheme,
      jobType: jobType,
      status: normalizedStatus,
      customLabel: customLabel,
      errorMessage: errorMessage,
    );

    final isActive =
        normalizedStatus == 'queued' || normalizedStatus == 'running';
    final isFailed = normalizedStatus == 'failed';

    return ComicPanel(
      onTap: onTap,
      color: colorScheme.surfaceContainerHighest,
      padding: EdgeInsets.zero,
      borderWidth: AppTheme.borderWidth,
      shadowOffset: const Offset(2, 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: compact ? 8 : 10,
            ),
            child: Row(
              children: <Widget>[
                _StatusLeadingIcon(
                  icon: meta.icon,
                  accentColor: meta.accentColor,
                  iconColor: meta.foregroundColor,
                  borderColor: colorScheme.outline,
                  isRunning: normalizedStatus == 'running',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        meta.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta.subtitle,
                        maxLines: isFailed ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: isFailed
                              ? colorScheme.error
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (trailing != null) ...<Widget>[
                  trailing!,
                  const SizedBox(width: 6),
                ],
                ComicRibbonTag(
                  label: meta.badgeLabel,
                  backgroundColor: meta.accentColor,
                  foregroundColor: meta.foregroundColor,
                ),
                if (!isActive && onDismiss != null) ...<Widget>[
                  const SizedBox(width: 6),
                  ComicPressable(
                    onTap: onDismiss,
                    shadowOffset: const Offset(1, 1),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isActive)
            LinearProgressIndicator(
              minHeight: 3,
              backgroundColor: colorScheme.outlineVariant,
              valueColor: AlwaysStoppedAnimation<Color>(meta.accentColor),
            ),
        ],
      ),
    );
  }
}

class _StatusLeadingIcon extends StatelessWidget {
  const _StatusLeadingIcon({
    required this.icon,
    required this.accentColor,
    required this.iconColor,
    required this.borderColor,
    required this.isRunning,
  });

  final IconData icon;
  final Color accentColor;
  final Color iconColor;
  final Color borderColor;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: accentColor,
        border: Border.all(color: borderColor, width: AppTheme.borderWidth),
      ),
      child: Center(
        child: isRunning
            ? SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                ),
              )
            : Icon(icon, size: 16, color: iconColor),
      ),
    );
  }
}

class _JobVisualMeta {
  const _JobVisualMeta({
    required this.label,
    required this.subtitle,
    required this.badgeLabel,
    required this.icon,
    required this.accentColor,
    required this.foregroundColor,
  });

  final String label;
  final String subtitle;
  final String badgeLabel;
  final IconData icon;
  final Color accentColor;
  final Color foregroundColor;

  factory _JobVisualMeta.from({
    required ColorScheme colorScheme,
    required String? jobType,
    required String status,
    required String? customLabel,
    required String? errorMessage,
  }) {
    final (Color accent, Color fg, String badge, String defaultSubtitle) =
        switch (status) {
      'running' => (
          colorScheme.tertiary,
          colorScheme.onTertiary,
          'RUNNING',
          'In progress...',
        ),
      'succeeded' => (
          AppColors.success,
          colorScheme.onPrimary,
          'DONE',
          'Completed',
        ),
      'failed' => (
          colorScheme.error,
          colorScheme.onError,
          'FAILED',
          (errorMessage != null && errorMessage.trim().isNotEmpty)
              ? errorMessage.trim()
              : 'Something went wrong',
        ),
      'cancelled' => (
          colorScheme.onSurfaceVariant,
          colorScheme.surface,
          'CANCELLED',
          'Cancelled',
        ),
      _ => (
          AppColors.comicTeal,
          colorScheme.onPrimary,
          'QUEUED',
          'Waiting in queue...',
        ),
    };

    final (String defaultLabel, IconData icon) = switch (jobType) {
      'story_discovery' => (
          status == 'succeeded'
              ? 'Story discovery complete'
              : 'Exploring story ideas',
          Icons.explore_rounded,
        ),
      'concept_generation' => (
          status == 'succeeded' ? 'Concept ready' : 'Drafting story concept',
          Icons.lightbulb_rounded,
        ),
      'character_generation' => (
          status == 'succeeded' ? 'Characters ready' : 'Creating characters',
          Icons.groups_rounded,
        ),
      'character_image' => (
          status == 'succeeded'
              ? 'Character illustration ready'
              : 'Illustrating character',
          Icons.portrait_rounded,
        ),
      'outline_generation' => (
          status == 'succeeded' ? 'Outline ready' : 'Building story outline',
          Icons.account_tree_rounded,
        ),
      'scene_generation' => (
          status == 'succeeded' ? 'Scene ready' : 'Writing scene',
          Icons.movie_creation_rounded,
        ),
      'storyboard_generation' => (
          status == 'succeeded'
              ? 'Storyboard ready'
              : 'Laying out storyboard',
          Icons.view_carousel_rounded,
        ),
      'panel_image_generation' || 'panel_regeneration' => (
          status == 'succeeded' ? 'Comic panels ready' : 'Drawing comic panels',
          Icons.auto_awesome_rounded,
        ),
      'comic_render' => (
          status == 'succeeded'
              ? 'Comic pages rendered'
              : 'Rendering comic pages',
          Icons.menu_book_rounded,
        ),
      'export' => (
          status == 'succeeded' ? 'Export ready' : 'Exporting comic',
          Icons.download_rounded,
        ),
      _ => (
          status == 'succeeded' ? 'AI task complete' : 'Running AI task',
          Icons.bolt_rounded,
        ),
    };

    return _JobVisualMeta(
      label: customLabel ?? defaultLabel,
      subtitle: defaultSubtitle,
      badgeLabel: badge,
      icon: icon,
      accentColor: accent,
      foregroundColor: fg,
    );
  }
}
