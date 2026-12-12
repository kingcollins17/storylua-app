import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design.dart';
import '../../../core/models/models.dart';
import '../../controllers/comic_studio_controller.dart';
import '../../controllers/comic_studio_state.dart';

/// Top bar for Comic Studio showing navigation, AI status tag, refresh, and
/// donate action.
class StudioTopBar extends ConsumerWidget {
  const StudioTopBar({
    super.key,
    required this.storyId,
    required this.onBackTap,
    required this.onRefreshTap,
    this.onDeleteTap,
    this.onDonateTap,
  });

  final String storyId;
  final VoidCallback onBackTap;
  final VoidCallback onRefreshTap;
  final VoidCallback? onDeleteTap;
  final VoidCallback? onDonateTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    final ({bool isSending, bool isRefreshing}) status = ref.watch(
      comicStudioControllerProvider(storyId).select(
        (AsyncValue<ComicStudioState> asyncState) => (
          isSending: asyncState.value?.isSendingMessage ?? false,
          isRefreshing: asyncState.value?.isRefreshing ?? false,
        ),
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.comicTeal,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 2.5),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: <Widget>[
            ComicPanel(
              onTap: onBackTap,
              color: AppColors.panelSurface,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shadowOffset: const Offset(2, 2),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: AppColors.inkBlack,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ComicPanel(
                color: AppColors.comicYellow,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shadowOffset: const Offset(3, 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'Comic Studio',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.inkBlack,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ComicRibbonTag(
                      label: status.isSending ? 'INKING...' : 'AI READY',
                      backgroundColor: status.isSending
                          ? AppColors.comicRed
                          : AppColors.success,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            _CircleActionButton(
              icon: status.isRefreshing
                  ? Icons.hourglass_top_rounded
                  : Icons.refresh_rounded,
              onTap: status.isRefreshing ? null : onRefreshTap,
              tooltip: 'Refresh story',
            ),
            if (onDeleteTap != null) ...<Widget>[
              const SizedBox(width: 6),
              _CircleActionButton(
                icon: Icons.delete_outline_rounded,
                iconColor: AppColors.comicRed,
                onTap: status.isRefreshing ? null : onDeleteTap,
                tooltip: 'Delete story',
              ),
            ],
            if (onDonateTap != null) ...<Widget>[
              const SizedBox(width: 6),
              _CircleActionButton(
                icon: Icons.favorite_rounded,
                iconColor: AppColors.comicRed,
                onTap: onDonateTap,
                tooltip: 'Support & Donate',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.iconColor = AppColors.inkBlack,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ComicPressable.builder(
        onTap: onTap,
        shadowOffset: const Offset(2, 2),
        builder: (context, isPressed) => AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          curve: Curves.easeOut,
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.panelSurface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.inkBlack, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.inkBlack,
                offset: isPressed ? Offset.zero : const Offset(2, 2),
              ),
            ],
          ),
          child: Icon(
            icon,
            size: 20,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}

/// Compact summary bar showing the active story title, character count, and
/// panel count.
class BlueprintStatusStrip extends ConsumerWidget {
  const BlueprintStatusStrip({
    super.key,
    required this.storyId,
    required this.onTap,
  });

  final String storyId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ({String title, int characterCount, int panelCount})? summary =
        ref.watch(
      comicStudioControllerProvider(storyId).select(
        (AsyncValue<ComicStudioState> asyncState) {
          final StoryFull? story = asyncState.value?.story;
          if (story == null) return null;
          return (
            title: (story.title != null && story.title!.trim().isNotEmpty)
                ? story.title!.trim()
                : 'Untitled Story',
            characterCount: story.characters?.length ?? 0,
            panelCount: _countPanels(story),
          );
        },
      ),
    );

    if (summary == null) return const SizedBox.shrink();

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? AppColors.noirSurfaceAlt : AppColors.panelSurfaceAlt;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 2),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.comicRed,
              border: Border.all(color: AppColors.inkBlack, width: 2),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              size: 18,
              color: AppColors.panelSurface,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  summary.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  '${summary.characterCount} chars  •  ${summary.panelCount} panels',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ComicPillButton(
            label: 'View Blueprint',
            icon: Icons.view_quilt_rounded,
            backgroundColor: AppColors.comicYellow,
            foregroundColor: AppColors.inkBlack,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            fontSize: 12,
            shadowOffset: const Offset(2, 2),
            onPressed: onTap,
          ),
        ],
      ),
    );
  }

  static int _countPanels(StoryFull story) {
    int count = 0;
    for (final ChapterFull chapter in story.chapters ?? const <ChapterFull>[]) {
      for (final SceneRead scene in chapter.scenes ?? const <SceneRead>[]) {
        count += scene.page?.panels?.length ?? 0;
      }
    }
    return count;
  }
}

