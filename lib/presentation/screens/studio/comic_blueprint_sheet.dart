import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/extensions/image_extensions.dart';
import '../../../core/models/models.dart';
import '../../controllers/comic_studio_controller.dart';
import '../../controllers/comic_studio_state.dart';

/// Modal bottom sheet displaying the live [StoryFull] structure managed by
/// [ComicStudioController].
class ComicBlueprintSheet extends ConsumerStatefulWidget {
  const ComicBlueprintSheet({
    super.key,
    required this.storyId,
  });

  final String storyId;

  @override
  ConsumerState<ComicBlueprintSheet> createState() =>
      _ComicBlueprintSheetState();
}

class _ComicBlueprintSheetState extends ConsumerState<ComicBlueprintSheet> {
  String? _renderingSceneId;

  Future<void> _handleSceneTap(SceneRead scene) async {
    final String? pageUrl = scene.page?.renderedAssetUrl?.trim();
    if (pageUrl != null && pageUrl.isNotEmpty) {
      await showDialog<void>(
        context: context,
        barrierColor: AppColors.inkBlack.withValues(alpha: 0.85),
        builder: (_) => _ComicPageViewerDialog(
          sceneTitle: _sceneTitle(scene),
          pageNumber: scene.page?.pageNumber,
          imageUrl: pageUrl,
        ),
      );
      return;
    }

    final String? sceneId = scene.id;
    if (sceneId == null || sceneId.isEmpty) {
      context.showComicToast(message: 'Scene ID is missing.');
      return;
    }

    final bool isBusy = ref
            .read(comicStudioControllerProvider(widget.storyId))
            .value
            ?.isRenderingPage ??
        false;
    if (isBusy) return;

    setState(() => _renderingSceneId = sceneId);
    await ref
        .read(comicStudioControllerProvider(widget.storyId).notifier)
        .renderComicPage(
      sceneId: sceneId,
      onSuccess: () {
        if (mounted) {
          context.showComicToast(
            message: 'Comic page rendered!',
            type: ComicMessageType.success,
          );
        }
      },
      onError: (Object error) {
        if (mounted) {
          context.showComicToast(
            message: error.toString(),
            type: ComicMessageType.error,
          );
        }
      },
    );

    if (mounted) {
      setState(() => _renderingSceneId = null);
    }
  }

  static String _sceneTitle(SceneRead scene) {
    return scene.title?.trim().isNotEmpty == true
        ? scene.title!.trim()
        : 'Scene ${scene.sceneNumber ?? ''}';
  }

  @override
  Widget build(BuildContext context) {
    final ({StoryFull? story, bool isRenderingPage}) studioSlice = ref.watch(
      comicStudioControllerProvider(widget.storyId).select(
        (AsyncValue<ComicStudioState> asyncState) => (
          story: asyncState.value?.story,
          isRenderingPage: asyncState.value?.isRenderingPage ?? false,
        ),
      ),
    );

    final StoryFull? story = studioSlice.story;
    if (story == null) return const SizedBox.shrink();

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? AppColors.noirBackground : AppColors.paperBackground;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    final String title =
        (story.title != null && story.title!.trim().isNotEmpty)
            ? story.title!.trim()
            : 'Untitled Story';
    final String genreLabel = (story.genre != null && story.genre!.isNotEmpty)
        ? story.genre!.first
        : (story.currentStage?.name.toUpperCase() ?? 'DRAFT');
    final List<CharacterRead> characters =
        story.characters ?? const <CharacterRead>[];
    final List<SceneRead> scenes = _collectScenes(story);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Comic Structure',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  ComicRibbonTag(
                    label: genreLabel,
                    backgroundColor: AppColors.comicTeal,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ComicPanel(
                color: AppColors.comicYellow,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.book_rounded, color: AppColors.inkBlack),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppColors.inkBlack,
                                  fontWeight: FontWeight.w900,
                                ),
                      ),
                    ),
                  ],
                ),
              ),
              if (story.logline != null &&
                  story.logline!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  story.logline!.trim(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 14),
              Text(
                'Characters (${characters.length})',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              if (characters.isEmpty)
                Text(
                  'No characters yet.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: characters.map((CharacterRead character) {
                    final String roleSuffix = character.role != null
                        ? ' (${character.role!.name})'
                        : '';
                    return ComicPanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      shadowOffset: const Offset(2, 2),
                      child: Text(
                        '${character.name ?? 'Unnamed'}$roleSuffix',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 14),
              Text(
                'Scenes (${scenes.length})',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              if (scenes.isEmpty)
                Text(
                  'No scenes yet.',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                ...scenes.map((SceneRead scene) {
                  final bool isThisSceneRendering =
                      studioSlice.isRenderingPage &&
                          _renderingSceneId != null &&
                          _renderingSceneId == scene.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SceneBlueprintRow(
                      scene: scene,
                      sceneTitle: _sceneTitle(scene),
                      isRendering: isThisSceneRendering,
                      isDisabled:
                          studioSlice.isRenderingPage && !isThisSceneRendering,
                      onTap: () => _handleSceneTap(scene),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  static List<SceneRead> _collectScenes(StoryFull story) {
    final List<SceneRead> result = <SceneRead>[];
    for (final ChapterFull chapter in story.chapters ?? const <ChapterFull>[]) {
      if (chapter.scenes != null) {
        result.addAll(chapter.scenes!);
      }
    }
    return result;
  }
}

class _SceneBlueprintRow extends StatelessWidget {
  const _SceneBlueprintRow({
    required this.scene,
    required this.sceneTitle,
    required this.isRendering,
    required this.isDisabled,
    required this.onTap,
  });

  final SceneRead scene;
  final String sceneTitle;
  final bool isRendering;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final int panelCount = scene.page?.panels?.length ?? 0;
    final String? pageUrl = scene.page?.renderedAssetUrl?.trim();
    final bool hasPage = pageUrl != null && pageUrl.isNotEmpty;

    final Color? panelColor = hasPage
        ? AppColors.comicTeal.withValues(alpha: 0.14)
        : null;

    final String subtitle = hasPage
        ? '$panelCount ${panelCount == 1 ? 'panel' : 'panels'} • Tap to view page'
        : isRendering
            ? 'Rendering comic page...'
            : '$panelCount ${panelCount == 1 ? 'panel' : 'panels'} • Tap to render';

    return Opacity(
      opacity: isDisabled && !hasPage ? 0.6 : 1,
      child: ComicPanel(
        onTap: isDisabled && !hasPage ? null : onTap,
        color: panelColor,
        padding: const EdgeInsets.all(10),
        shadowOffset: const Offset(2, 2),
        child: Row(
          children: <Widget>[
            if (hasPage)
              pageUrl.image(
                width: 34,
                height: 44,
                fit: BoxFit.cover,
                backgroundColor: colorScheme.surfaceContainerHighest,
                border: Border.all(
                  color: colorScheme.outline,
                  width: AppTheme.borderWidth,
                ),
                errorWidget: const Icon(
                  Icons.auto_stories_rounded,
                  size: 18,
                  color: AppColors.comicTeal,
                ),
              )
            else
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  border: Border.all(
                    color: colorScheme.outline,
                    width: AppTheme.borderWidth,
                  ),
                ),
                child: Center(
                  child: isRendering
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          Icons.crop_square_rounded,
                          size: 16,
                          color: AppColors.comicRed,
                        ),
                ),
              ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    sceneTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: hasPage
                          ? AppColors.comicTeal
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ComicRibbonTag(
              label: hasPage
                  ? 'VIEW PAGE'
                  : isRendering
                      ? 'RENDERING'
                      : 'RENDER',
              backgroundColor:
                  hasPage ? AppColors.comicTeal : AppColors.comicYellow,
              foregroundColor:
                  hasPage ? colorScheme.onPrimary : AppColors.inkBlack,
            ),
          ],
        ),
      ),
    );
  }
}

class _ComicPageViewerDialog extends StatelessWidget {
  const _ComicPageViewerDialog({
    required this.sceneTitle,
    required this.pageNumber,
    required this.imageUrl,
  });

  final String sceneTitle;
  final int? pageNumber;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? AppColors.noirBackground : AppColors.paperBackground;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: borderColor, width: 2.5),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: borderColor,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.comicYellow,
                border: Border(
                  bottom: BorderSide(color: borderColor, width: 2),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      pageNumber != null
                          ? 'Page $pageNumber • $sceneTitle'
                          : sceneTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.inkBlack,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ComicPressable(
                    onTap: () => Navigator.of(context).pop(),
                    shadowOffset: const Offset(2, 2),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: imageUrl.image(
                  fit: BoxFit.contain,
                  progressIndicatorBuilder: (
                    BuildContext context,
                    String url,
                    DownloadProgress progress,
                  ) {
                    return SizedBox(
                      height: 300,
                      width: double.infinity,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: progress.progress,
                          color: AppColors.comicTeal,
                        ),
                      ),
                    );
                  },
                  errorWidget: SizedBox(
                    height: 240,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Could not load comic page image.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

