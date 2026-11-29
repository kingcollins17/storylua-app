import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';
import '../../core/extensions/context_extensions.dart';

/// Main home screen for StoryLua, adapted to a bold neo-brutalist comic-book
/// layout with sharp ink-bordered panels, teal category cards, and yellow CTAs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedFilter = 0;

  static const List<String> _filters = <String>[
    'All',
    'Manga',
    'Superhero',
    'Sci-Fi',
    'Fantasy',
  ];

  static const List<({String title, String subtitle})> _categories =
      <({String title, String subtitle})>[
    (title: 'Fantasy', subtitle: '(317 AI prompts)'),
    (title: 'Science-Fiction', subtitle: '(209 AI prompts)'),
    (title: 'Superhero', subtitle: '(184 AI prompts)'),
    (title: 'Horror & Mystery', subtitle: '(129 AI prompts)'),
    (title: 'For kids', subtitle: '(701 AI prompts)'),
  ];

  void _showFeedback(String message) {
    context.showComicToast(message: message);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // Subtle decorative comic pop circles in the background
          const Positioned(
            right: -28,
            top: 260,
            child: _PopCircle(size: 72, color: AppColors.comicPurple),
          ),
          const Positioned(
            left: -24,
            bottom: 110,
            child: _PopCircle(size: 64, color: AppColors.comicCoral),
          ),
          Column(
            children: <Widget>[
              _ComicHeaderSection(
                filters: _filters,
                selectedFilter: _selectedFilter,
                onFilterTap: (int index) =>
                    setState(() => _selectedFilter = index),
                onSearchTap: () => _showFeedback('Search comics & prompts'),
                onSettingsTap: () => context.push(AppRoutes.settings),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        width: double.infinity,
                        child: ComicPillButton(
                          label: 'Create New Comic',
                          icon: Icons.auto_awesome_outlined,
                          backgroundColor: AppColors.comicYellow,
                          foregroundColor: AppColors.inkBlack,
                          onPressed: () => context.push(AppRoutes.studio),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Categories',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List<Widget>.generate(_categories.length, (int index) {
                        final ({String title, String subtitle}) category =
                            _categories[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == _categories.length - 1 ? 0 : 12,
                          ),
                          child: _ComicCategoryCard(
                            title: category.title,
                            subtitle: category.subtitle,
                            onTap: () => _showFeedback(
                              'Opening ${category.title} templates',
                            ),
                          ),
                        );
                      }),
                    ],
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

class _ComicHeaderSection extends StatelessWidget {
  const _ComicHeaderSection({
    required this.filters,
    required this.selectedFilter,
    required this.onFilterTap,
    required this.onSearchTap,
    required this.onSettingsTap,
  });

  final List<String> filters;
  final int selectedFilter;
  final ValueChanged<int> onFilterTap;
  final VoidCallback onSearchTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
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
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    ComicPanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shadowOffset: const Offset(2, 2),
                      color: AppColors.panelSurface,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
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
                    _CircleIconButton(
                      icon: Icons.settings_outlined,
                      onTap: onSettingsTap,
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
                      children: <Widget>[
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
            children: <Widget>[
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
                    itemBuilder: (BuildContext context, int index) {
                      final bool isSelected = index == selectedFilter;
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

class _ComicCategoryCard extends StatelessWidget {
  const _ComicCategoryCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ComicPanel(
      color: AppColors.comicTeal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      shadowOffset: const Offset(4, 4),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.panelSurface,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.panelSurface.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          _CircleIconButton(
            icon: Icons.arrow_forward_rounded,
            onTap: onTap,
          ),
        ],
      ),
    );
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
    return GestureDetector(
      onTap: onTap,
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

class _PopCircle extends StatelessWidget {
  const _PopCircle({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.inkBlack, width: 2),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: AppColors.inkBlack,
              offset: Offset(3, 3),
            ),
          ],
        ),
      ),
    );
  }
}
