import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storylua/core/models/models.dart';
import 'package:storylua/presentation/controllers/story_ai_job_providers.dart';
import 'package:storylua/presentation/widgets/ai_job_status_banner.dart';

void main() {
  Widget buildTestApp({
    required List<StoryJob> jobs,
    Map<String, AIJobRead>? liveJobsById,
    void Function(String jobId)? onDismissJob,
  }) {
    final Map<String, AIJobRead> overridesMap = liveJobsById ?? const <String, AIJobRead>{};

    return ProviderScope(
      overrides: [
        storyAiJobPollingProvider.overrideWith((Ref ref, StoryAiJobPollingConfig config) {
          final AIJobRead snapshot = overridesMap[config.jobId] ??
              AIJobRead(
                id: config.jobId,
                storyId: config.storyId,
                jobType: 'comic_render',
                status: 'queued',
              );
          return Stream<AIJobRead>.value(snapshot);
        }),
      ],
      child: MaterialApp(
        theme: ThemeData.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: StoryAiJobQueueBanner(
              storyId: 'story-1',
              jobs: jobs,
              compact: true,
              autoDismissDelay: null,
              onDismissJob: onDismissJob,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders single job inline when count <= collapseThreshold',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(
        jobs: const <StoryJob>[
          StoryJob(jobId: 'job-1', jobType: 'comic_render', status: 'queued'),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(AiJobStatusCard), findsOneWidget);
    expect(find.text('Rendering comic pages'), findsOneWidget);
    expect(find.text('QUEUED'), findsOneWidget);
  });

  testWidgets(
      'collapses multiple jobs into summary card and opens bottom sheet on tap',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(
        jobs: const <StoryJob>[
          StoryJob(jobId: 'job-1', jobType: 'comic_render', status: 'queued'),
          StoryJob(jobId: 'job-2', jobType: 'comic_render', status: 'queued'),
          StoryJob(jobId: 'job-3', jobType: 'comic_render', status: 'queued'),
        ],
      ),
    );
    await tester.pump();

    // Collapsed into a single summary card instead of 3 stacked cards.
    expect(find.byType(AiJobStatusCard), findsNothing);
    expect(find.text('3 AI tasks queued'), findsOneWidget);
    expect(find.text('3 QUEUED'), findsOneWidget);

    // Tap to open the queue bottom sheet.
    await tester.tap(find.text('3 AI tasks queued'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('AI Task Queue'), findsOneWidget);
    expect(find.text('3 TASKS'), findsOneWidget);
    expect(find.byType(AiJobStatusCard), findsNWidgets(3));
  });
}
