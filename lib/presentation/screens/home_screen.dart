import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/error_extensions.dart';
import '../../core/models/models.dart';
import '../controllers/stories_controller.dart';

/// Main home screen for StoryLua, adapted to a bold neo-brutalist comic-book
/// layout with sharp ink-bordered panels, teal story cards, and yellow CTAs.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedFilter = 0;

  static const List<String> _filters = [
    'All',
    'Manga',
    'Superhero',
    'Sci-Fi',
    'Fantasy',
  ];

  void _showFeedback(String message) {
    context.showComicToast(message: message);
  }

  void _openStory(StoryBrief story) {
    final storyId = story.id;
    if (storyId == null || storyId.isEmpty) return;

    context.pushNamed(
      AppRoutes.studioName,
      pathParameters: {'storyId': storyId},
    );
  }

  Future<void> _refreshStories() {
    return ref.read(storiesControllerProvider.notifier).refresh(
      onError: (error) {
        if (!mounted) return;
        context.showComicFlushbar(
          message: error.toString(),
          type: ComicMessageType.error,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final storiesAsync = ref.watch(storiesControllerProvider);

    return Scaffold(
      body: Stack(
        children: [
          const _ComicFloatingBubbles(),
          Column(
            children: [
              _ComicHeaderSection(
                filters: _filters,
                selectedFilter: _selectedFilter,
                onFilterTap: (index) => setState(() => _selectedFilter = index),
                onSearchTap: () => _showFeedback('Search comics & prompts'),
                onDonateTap: () => context.push(AppRoutes.donate),
                onSettingsTap: () => context.push(AppRoutes.settings),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshStories,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ComicPillButton(
                            label: 'Create New Comic',
                            icon: Icons.auto_awesome_outlined,
                            backgroundColor: AppColors.comicYellow,
                            foregroundColor: AppColors.inkBlack,
                            onPressed: () =>
                                context.push(AppRoutes.createStory),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Your Stories',
                              style: textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            _CircleIconButton(
                              icon: Icons.refresh_rounded,
                              onTap: _refreshStories,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _StoriesSection(
                          storiesAsync: storiesAsync,
                          selectedFilterLabel: _filters[_selectedFilter],
                          onClearFilter: () =>
                              setState(() => _selectedFilter = 0),
                          onStoryTap: _openStory,
                          onRetry: _refreshStories,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StoriesSection extends StatelessWidget {
  const _StoriesSection({
    required this.storiesAsync,
    required this.selectedFilterLabel,
    required this.onClearFilter,
    required this.onStoryTap,
    required this.onRetry,
  });

  final AsyncValue<List<StoryBrief>> storiesAsync;
  final String selectedFilterLabel;
  final VoidCallback onClearFilter;
  final ValueChanged<StoryBrief> onStoryTap;
  final VoidCallback onRetry;

  static const Map<String, List<String>> _filterKeywords = {
    'Manga': ['manga', 'anime', 'shonen', 'shojo', 'seinen'],
    'Superhero': ['superhero', 'super hero', 'hero', 'vigilante', 'cape'],
    'Sci-Fi': [
      'sci-fi',
      'scifi',
      'sci fi',
      'science fiction',
      'cyberpunk',
      'futuristic',
      'neo-',
      'space',
    ],
    'Fantasy': [
      'fantasy',
      'magic',
      'myth',
      'dragon',
      'wizard',
      'medieval',
      'ancient',
    ],
  };

  List<StoryBrief> _filterStories(List<StoryBrief> stories) {
    if (selectedFilterLabel == 'All') return stories;
    final keywords = _filterKeywords[selectedFilterLabel] ??
        [selectedFilterLabel.toLowerCase()];

    return stories.where((story) {
      final searchable = [
        ...?story.genre,
        story.artStyle,
        story.title,
        story.initialIdea,
      ].whereType<String>().join(' ').toLowerCase();

      return keywords.any(searchable.contains);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return storiesAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => ComicPanel(
        padding: const EdgeInsets.all(16),
        shadowOffset: const Offset(4, 4),
        child: Column(
          children: [
            Text(
              error.toReadableError(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            ComicPillButton(
              label: 'Retry',
              onPressed: onRetry,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ],
        ),
      ),
      data: (stories) {
        if (stories.isEmpty) {
          return Center(
            child: SizedBox(
              width: double.infinity,
              child: ComicPanel(
                padding: const EdgeInsets.all(20),
                shadowOffset: const Offset(4, 4),
                child: Column(
                  children: [
                    const Icon(
                      Icons.auto_stories_outlined,
                      size: 30,
                      color: AppColors.comicTeal,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No stories yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap "Create New Comic" above to start your first story.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final filteredStories = _filterStories(stories);
        if (filteredStories.isEmpty) {
          return Center(
            child: SizedBox(
              width: double.infinity,
              child: ComicPanel(
                padding: const EdgeInsets.all(20),
                shadowOffset: const Offset(4, 4),
                child: Column(
                  children: [
                    const Icon(
                      Icons.filter_list_off_rounded,
                      size: 30,
                      color: AppColors.comicTeal,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No $selectedFilterLabel stories',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Try another filter or view all your stories.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    ComicPillButton(
                      label: 'Show All',
                      onPressed: onClearFilter,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          children: List.generate(filteredStories.length, (index) {
            final story = filteredStories[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == filteredStories.length - 1 ? 0 : 12,
              ),
              child: _StoryCard(
                story: story,
                onTap: () => onStoryTap(story),
              ),
            );
          }),
        );
      },
    );
  }
}

class _ComicHeaderSection extends StatelessWidget {
  const _ComicHeaderSection({
    required this.filters,
    required this.selectedFilter,
    required this.onFilterTap,
    required this.onSearchTap,
    required this.onDonateTap,
    required this.onSettingsTap,
  });

  final List<String> filters;
  final int selectedFilter;
  final ValueChanged<int> onFilterTap;
  final VoidCallback onSearchTap;
  final VoidCallback onDonateTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 22),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 34),
          decoration: BoxDecoration(
            color: AppColors.comicTeal,
            border: Border(
              bottom: BorderSide(color: borderColor, width: 2.5),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ComicPanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shadowOffset: const Offset(2, 2),
                      color: AppColors.panelSurface,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            size: 16,
                            color: AppColors.comicRed,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'AI Studio',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: AppColors.inkBlack,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ComicPanel(
                          onTap: onDonateTap,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          shadowOffset: const Offset(2, 2),
                          color: AppColors.comicYellow,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.favorite_rounded,
                                size: 15,
                                color: AppColors.comicRed,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Donate',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: AppColors.inkBlack,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CircleIconButton(
                          icon: Icons.settings_outlined,
                          onTap: onSettingsTap,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Center(
                  child: ComicPanel(
                    color: AppColors.comicYellow,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shadowOffset: const Offset(4, 4),
                    child: Column(
                      children: [
                        Text(
                          'StoryLua Comics',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                color: AppColors.inkBlack,
                                letterSpacing: 1.0,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Create stories & comics with AI',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.inkBlack,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 2,
          child: Row(
            children: [
              ComicPanel(
                padding: const EdgeInsets.all(9),
                shadowOffset: const Offset(3, 3),
                color: AppColors.panelSurface,
                onTap: onSearchTap,
                child: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AppColors.inkBlack,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final isSelected = index == selectedFilter;
                      return ComicPanel(
                        color: isSelected
                            ? AppColors.comicYellow
                            : AppColors.panelSurface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shadowOffset: const Offset(3, 3),
                        onTap: () => onFilterTap(index),
                        child: Center(
                          child: Text(
                            filters[index],
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: AppColors.inkBlack,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.story,
    required this.onTap,
  });

  final StoryBrief story;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = (story.title != null && story.title!.trim().isNotEmpty)
        ? story.title!.trim()
        : 'Untitled Story';
    final subtitle = _buildSubtitle(story);

    return ComicPanel(
      color: AppColors.comicTeal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      shadowOffset: const Offset(4, 4),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.panelSurface,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.panelSurface.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _CircleIconButton(
            icon: Icons.arrow_forward_rounded,
            onTap: onTap,
          ),
        ],
      ),
    );
  }

  static String _buildSubtitle(StoryBrief story) {
    if (story.initialIdea != null && story.initialIdea!.trim().isNotEmpty) {
      return story.initialIdea!.trim();
    }
    final mode = story.creationMode?.name ?? 'guided';
    final stage = story.currentStage?.name ?? 'discovery';
    return '$mode • $stage';
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ComicPressable(
      onTap: onTap,
      shadowOffset: const Offset(2, 2),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.panelSurface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.inkBlack, width: 2),
        ),
        child: Icon(icon, size: 18, color: AppColors.inkBlack),
      ),
    );
  }
}

class _BubbleSpec {
  const _BubbleSpec({
    required this.xFraction,
    required this.yFraction,
    required this.size,
    required this.color,
    required this.driftX,
    required this.driftY,
    required this.phase,
    this.speedMultiplier = 1,
    this.shadowOffset = const Offset(3, 3),
  });

  final double xFraction;
  final double yFraction;
  final double size;
  final Color color;
  final double driftX;
  final double driftY;
  final double phase;
  final int speedMultiplier;
  final Offset shadowOffset;
}

class _ComicFloatingBubbles extends StatefulWidget {
  const _ComicFloatingBubbles();

  @override
  State<_ComicFloatingBubbles> createState() => _ComicFloatingBubblesState();
}

class _ComicFloatingBubblesState extends State<_ComicFloatingBubbles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const List<_BubbleSpec> _bubbles = <_BubbleSpec>[
    // Edge hero pop circles
    _BubbleSpec(
      xFraction: 0.96,
      yFraction: 0.34,
      size: 74,
      color: AppColors.comicPurple,
      driftX: 10,
      driftY: 16,
      phase: 0.2,
      speedMultiplier: 1,
    ),
    _BubbleSpec(
      xFraction: 0.02,
      yFraction: 0.84,
      size: 66,
      color: AppColors.comicCoral,
      driftX: 12,
      driftY: -14,
      phase: 1.4,
      speedMultiplier: 1,
    ),
    _BubbleSpec(
      xFraction: 0.95,
      yFraction: 0.72,
      size: 56,
      color: AppColors.comicYellow,
      driftX: -12,
      driftY: 14,
      phase: 2.6,
      speedMultiplier: 1,
    ),
    _BubbleSpec(
      xFraction: 0.04,
      yFraction: 0.42,
      size: 46,
      color: AppColors.comicCyan,
      driftX: 14,
      driftY: 10,
      phase: 3.8,
      speedMultiplier: 2,
    ),
    // Mid-field comic accent dots
    _BubbleSpec(
      xFraction: 0.78,
      yFraction: 0.56,
      size: 32,
      color: AppColors.comicRed,
      driftX: 10,
      driftY: -12,
      phase: 0.9,
      speedMultiplier: 2,
      shadowOffset: Offset(2, 2),
    ),
    _BubbleSpec(
      xFraction: 0.24,
      yFraction: 0.68,
      size: 26,
      color: AppColors.comicBlue,
      driftX: -10,
      driftY: 12,
      phase: 2.1,
      speedMultiplier: 2,
      shadowOffset: Offset(2, 2),
    ),
    _BubbleSpec(
      xFraction: 0.62,
      yFraction: 0.88,
      size: 38,
      color: AppColors.comicTeal,
      driftX: 14,
      driftY: -10,
      phase: 4.5,
      speedMultiplier: 1,
      shadowOffset: Offset(2.5, 2.5),
    ),
    _BubbleSpec(
      xFraction: 0.34,
      yFraction: 0.92,
      size: 22,
      color: AppColors.comicYellow,
      driftX: 8,
      driftY: -14,
      phase: 5.2,
      speedMultiplier: 2,
      shadowOffset: Offset(2, 2),
    ),
    _BubbleSpec(
      xFraction: 0.86,
      yFraction: 0.94,
      size: 28,
      color: AppColors.comicPurple,
      driftX: -10,
      driftY: -10,
      phase: 3.1,
      speedMultiplier: 2,
      shadowOffset: Offset(2, 2),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;

          return AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              final double t = _controller.value * 2 * math.pi;

              return Stack(
                children: _bubbles.map((_BubbleSpec bubble) {
                  final double angle = t * bubble.speedMultiplier + bubble.phase;
                  final double dx = math.sin(angle) * bubble.driftX;
                  final double dy = math.cos(angle) * bubble.driftY;
                  final double scale = 1.0 + 0.06 * math.sin(angle * 2);

                  final double left =
                      (width * bubble.xFraction) - (bubble.size / 2) + dx;
                  final double top =
                      (height * bubble.yFraction) - (bubble.size / 2) + dy;

                  return Positioned(
                    left: left,
                    top: top,
                    child: Transform.scale(
                      scale: scale,
                      child: _PopCircle(
                        size: bubble.size,
                        color: bubble.color,
                        shadowOffset: bubble.shadowOffset,
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          );
        },
      ),
    );
  }
}

class _PopCircle extends StatelessWidget {
  const _PopCircle({
    required this.size,
    required this.color,
    this.shadowOffset = const Offset(3, 3),
  });

  final double size;
  final Color color;
  final Offset shadowOffset;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;
    final Color shadowColor =
        isDark ? AppColors.comicYellow : AppColors.inkBlack;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: shadowOffset,
          ),
        ],
      ),
    );
  }
}
