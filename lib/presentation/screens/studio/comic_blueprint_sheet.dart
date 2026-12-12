import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/extensions/image_extensions.dart';
import '../../../core/models/models.dart';
import '../../../core/services/comic_pdf_export_service.dart';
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
  final ComicPdfExportService _pdfExportService = ComicPdfExportService();
  String? _renderingSceneId;
  String? _generatingCharacterId;
  String? _deletingCharacterId;
  String? _deletingSceneId;
  bool _isExportingPdf = false;

  Future<void> _handleExportPdf(
    StoryFull story,
    List<SceneRead> scenes,
  ) async {
    if (_isExportingPdf) return;

    setState(() => _isExportingPdf = true);
    try {
      final bool exported = await _pdfExportService.exportAndShareScenes(
        scenes: scenes,
        storyTitle: story.title,
      );
      if (mounted && exported) {
        context.showComicToast(
          message: 'Comic PDF ready to export!',
          type: ComicMessageType.success,
        );
      }
    } catch (error) {
      if (mounted) {
        context.showComicToast(
          message: error.toString(),
          type: ComicMessageType.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExportingPdf = false);
      }
    }
  }

  Future<void> _handleSceneTap(SceneRead scene) async {
    final String? pageUrl = scene.page?.renderedAssetUrl?.trim();
    if (pageUrl != null && pageUrl.isNotEmpty) {
      final List<CharacterRead> characters = ref
              .read(comicStudioControllerProvider(widget.storyId))
              .value
              ?.story
              .characters ??
          const <CharacterRead>[];
      final Map<String, String> characterNamesById = <String, String>{
        for (final CharacterRead c in characters)
          if (c.id != null &&
              c.id!.isNotEmpty &&
              c.name != null &&
              c.name!.trim().isNotEmpty)
            c.id!: c.name!.trim(),
      };

      await showDialog<void>(
        context: context,
        barrierColor: AppColors.inkBlack.withValues(alpha: 0.85),
        builder: (_) => _ComicAssetViewerDialog(
          title: scene.page?.pageNumber != null
              ? 'Page ${scene.page!.pageNumber} • ${_sceneTitle(scene)}'
              : _sceneTitle(scene),
          imageUrl: pageUrl,
          errorMessage: 'Could not load comic page image.',
          scene: scene,
          characterNamesById: characterNamesById,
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

  static String _characterTitle(CharacterRead character) {
    final String name = character.name?.trim().isNotEmpty == true
        ? character.name!.trim()
        : 'Unnamed';
    return character.role != null ? '$name (${character.role!.name})' : name;
  }

  static String? _primaryReferenceUrl(CharacterRead character) {
    final List<CharacterReferenceRead> refs =
        character.references ?? const <CharacterReferenceRead>[];
    String? fallbackUrl;
    for (final CharacterReferenceRead ref in refs) {
      final String? url = ref.assetUrl?.trim();
      if (url == null || url.isEmpty) continue;
      if (ref.isCanonical == true) return url;
      fallbackUrl ??= url;
    }
    return fallbackUrl;
  }

  Future<void> _handleCharacterTap(CharacterRead character) async {
    final String? referenceUrl = _primaryReferenceUrl(character);
    if (referenceUrl != null) {
      await showDialog<void>(
        context: context,
        barrierColor: AppColors.inkBlack.withValues(alpha: 0.85),
        builder: (_) => _ComicAssetViewerDialog(
          title: '${_characterTitle(character)} • Reference',
          imageUrl: referenceUrl,
          errorMessage: 'Could not load character reference image.',
          character: character,
        ),
      );
      return;
    }

    final String? characterId = character.id;
    if (characterId == null || characterId.isEmpty) {
      context.showComicToast(message: 'Character ID is missing.');
      return;
    }

    final bool isBusy = ref
            .read(comicStudioControllerProvider(widget.storyId))
            .value
            ?.isGeneratingReference ??
        false;
    if (isBusy) return;

    setState(() => _generatingCharacterId = characterId);
    await ref
        .read(comicStudioControllerProvider(widget.storyId).notifier)
        .generateCharacterReference(
      characterId: characterId,
      onSuccess: () {
        if (mounted) {
          context.showComicToast(
            message: 'Character reference generated!',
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
      setState(() => _generatingCharacterId = null);
    }
  }

  Future<bool> _confirmDelete({
    required String title,
    required String message,
  }) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ComicPanel(
            padding: const EdgeInsets.all(18),
            shadowOffset: const Offset(5, 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.comicRed,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.inkBlack, width: 2),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.panelSurface,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(dialogContext)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  message,
                  style: Theme.of(dialogContext).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    ComicPillButton(
                      label: 'Cancel',
                      backgroundColor: AppColors.panelSurface,
                      foregroundColor: AppColors.inkBlack,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      fontSize: 13,
                      shadowOffset: const Offset(2, 2),
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                    const SizedBox(width: 10),
                    ComicPillButton(
                      label: 'Delete',
                      backgroundColor: AppColors.comicRed,
                      foregroundColor: AppColors.panelSurface,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      fontSize: 13,
                      shadowOffset: const Offset(2, 2),
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return confirmed ?? false;
  }

  Future<void> _handleDeleteCharacter(CharacterRead character) async {
    final String? characterId = character.id;
    if (characterId == null || characterId.isEmpty) {
      context.showComicToast(message: 'Character ID is missing.');
      return;
    }

    final String name = _characterTitle(character);
    final bool confirmed = await _confirmDelete(
      title: 'Delete Character?',
      message:
          'Remove "$name" and all of its references and assets? This cannot be undone.',
    );
    if (!confirmed || !mounted) return;

    setState(() => _deletingCharacterId = characterId);
    try {
      await ref
          .read(comicStudioControllerProvider(widget.storyId).notifier)
          .deleteCharacter(
        characterId: characterId,
        onSuccess: () {
          if (!mounted) return;
          context.showComicToast(
            message: 'Deleted "$name".',
            type: ComicMessageType.success,
          );
        },
        onError: (Object error) {
          if (!mounted) return;
          context.showComicFlushbar(
            message: error.toString(),
            type: ComicMessageType.error,
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() => _deletingCharacterId = null);
      }
    }
  }

  Future<void> _handleDeleteScene(SceneRead scene) async {
    final String? sceneId = scene.id;
    if (sceneId == null || sceneId.isEmpty) {
      context.showComicToast(message: 'Scene ID is missing.');
      return;
    }

    final String title = _sceneTitle(scene);
    final bool confirmed = await _confirmDelete(
      title: 'Delete Scene?',
      message:
          'Remove "$title" and all its comic page, panels, storyboards, and assets? This cannot be undone.',
    );
    if (!confirmed || !mounted) return;

    setState(() => _deletingSceneId = sceneId);
    try {
      await ref
          .read(comicStudioControllerProvider(widget.storyId).notifier)
          .deleteScene(
        sceneId: sceneId,
        onSuccess: () {
          if (!mounted) return;
          context.showComicToast(
            message: 'Deleted "$title".',
            type: ComicMessageType.success,
          );
        },
        onError: (Object error) {
          if (!mounted) return;
          context.showComicFlushbar(
            message: error.toString(),
            type: ComicMessageType.error,
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() => _deletingSceneId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ({
      StoryFull? story,
      bool isRenderingPage,
      bool isGeneratingReference,
    }) studioSlice = ref.watch(
      comicStudioControllerProvider(widget.storyId).select(
        (AsyncValue<ComicStudioState> asyncState) => (
          story: asyncState.value?.story,
          isRenderingPage: asyncState.value?.isRenderingPage ?? false,
          isGeneratingReference:
              asyncState.value?.isGeneratingReference ?? false,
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
    final int renderedSceneCount =
        ComicPdfExportService.extractRenderedSources(scenes).length;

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
                  runSpacing: 8,
                  children: characters.map((CharacterRead character) {
                    final String? referenceUrl =
                        _primaryReferenceUrl(character);
                    final bool isThisGenerating =
                        studioSlice.isGeneratingReference &&
                            _generatingCharacterId != null &&
                            _generatingCharacterId == character.id;
                    final bool isThisDeleting =
                        _deletingCharacterId != null &&
                            _deletingCharacterId == character.id;
                    return _CharacterBlueprintChip(
                      character: character,
                      label: _characterTitle(character),
                      referenceUrl: referenceUrl,
                      isGenerating: isThisGenerating,
                      isDeleting: isThisDeleting,
                      isDisabled: isThisDeleting ||
                          (studioSlice.isGeneratingReference &&
                              !isThisGenerating &&
                              referenceUrl == null),
                      onTap: () => _handleCharacterTap(character),
                      onDelete: () => _handleDeleteCharacter(character),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Scenes (${scenes.length})',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (renderedSceneCount > 0)
                    _ExportPdfButton(
                      renderedCount: renderedSceneCount,
                      isExporting: _isExportingPdf,
                      onTap: () => _handleExportPdf(story, scenes),
                    ),
                ],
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
                  final bool isThisSceneDeleting =
                      _deletingSceneId != null && _deletingSceneId == scene.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SceneBlueprintRow(
                      scene: scene,
                      sceneTitle: _sceneTitle(scene),
                      isRendering: isThisSceneRendering,
                      isDeleting: isThisSceneDeleting,
                      isDisabled: isThisSceneDeleting ||
                          (studioSlice.isRenderingPage && !isThisSceneRendering),
                      onTap: () => _handleSceneTap(scene),
                      onDelete: () => _handleDeleteScene(scene),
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
    required this.isDeleting,
    required this.isDisabled,
    required this.onTap,
    required this.onDelete,
  });

  final SceneRead scene;
  final String sceneTitle;
  final bool isRendering;
  final bool isDeleting;
  final bool isDisabled;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final int panelCount = scene.page?.panels?.length ?? 0;
    final String? pageUrl = scene.page?.renderedAssetUrl?.trim();
    final bool hasPage = pageUrl != null && pageUrl.isNotEmpty;

    final bool isDark = theme.brightness == Brightness.dark;
    final Color baseSurface =
        isDark ? AppColors.noirSurface : AppColors.panelSurface;
    final Color? panelColor = hasPage
        ? Color.alphaBlend(
            AppColors.comicTeal.withValues(alpha: isDark ? 0.22 : 0.14),
            baseSurface,
          )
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
            const SizedBox(width: 8),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isDeleting ? null : onDelete,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: isDeleting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.comicRed,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterBlueprintChip extends StatelessWidget {
  const _CharacterBlueprintChip({
    required this.character,
    required this.label,
    required this.referenceUrl,
    required this.isGenerating,
    required this.isDeleting,
    required this.isDisabled,
    required this.onTap,
    required this.onDelete,
  });

  final CharacterRead character;
  final String label;
  final String? referenceUrl;
  final bool isGenerating;
  final bool isDeleting;
  final bool isDisabled;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final bool hasReference = referenceUrl != null && referenceUrl!.isNotEmpty;

    final bool isDark = theme.brightness == Brightness.dark;
    final Color baseSurface =
        isDark ? AppColors.noirSurface : AppColors.panelSurface;
    final Color? panelColor = hasReference
        ? Color.alphaBlend(
            AppColors.comicTeal.withValues(alpha: isDark ? 0.22 : 0.14),
            baseSurface,
          )
        : null;

    return Opacity(
      opacity: isDisabled ? 0.6 : 1,
      child: ComicPanel(
        onTap: isDisabled ? null : onTap,
        color: panelColor,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        shadowOffset: const Offset(2, 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (hasReference)
              referenceUrl!.image(
                width: 28,
                height: 28,
                fit: BoxFit.cover,
                backgroundColor: colorScheme.surfaceContainerHighest,
                border: Border.all(
                  color: colorScheme.outline,
                  width: AppTheme.borderWidth,
                ),
                errorWidget: const Icon(
                  Icons.person_rounded,
                  size: 16,
                  color: AppColors.comicTeal,
                ),
              )
            else
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  border: Border.all(
                    color: colorScheme.outline,
                    width: AppTheme.borderWidth,
                  ),
                ),
                child: Center(
                  child: isGenerating
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          Icons.person_add_alt_1_rounded,
                          size: 15,
                          color: AppColors.comicRed,
                        ),
                ),
              ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  hasReference
                      ? 'Tap to view ref'
                      : isGenerating
                          ? 'Generating ref...'
                          : 'Tap to generate ref',
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: hasReference
                        ? AppColors.comicTeal
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isDeleting ? null : onDelete,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: isDeleting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: AppColors.comicRed,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComicAssetViewerDialog extends StatelessWidget {
  const _ComicAssetViewerDialog({
    required this.title,
    required this.imageUrl,
    this.errorMessage = 'Could not load image.',
    this.scene,
    this.character,
    this.characterNamesById = const <String, String>{},
  });

  final String title;
  final String imageUrl;
  final String errorMessage;
  final SceneRead? scene;
  final CharacterRead? character;
  final Map<String, String> characterNamesById;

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
                      title,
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
              child: (scene == null && character == null)
                  ? _buildZoomableImage(context)
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Container(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: borderColor,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: _buildZoomableImage(context),
                          ),
                          if (scene != null)
                            _SceneDetailsSection(
                              scene: scene!,
                              characterNamesById: characterNamesById,
                            ),
                          if (character != null)
                            _CharacterDetailsSection(character: character!),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoomableImage(BuildContext context) {
    return InteractiveViewer(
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
                errorMessage,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterDetailsSection extends StatelessWidget {
  const _CharacterDetailsSection({required this.character});

  final CharacterRead character;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    final String? shortDescription = character.shortDescription?.trim();
    final String? backstory = character.backstory?.trim();
    final Map<String, dynamic> appearance =
        character.appearance ?? const <String, dynamic>{};
    final Map<String, dynamic> personality =
        character.personality ?? const <String, dynamic>{};
    final bool hasAnyDetail = (shortDescription?.isNotEmpty ?? false) ||
        (backstory?.isNotEmpty ?? false) ||
        appearance.isNotEmpty ||
        personality.isNotEmpty ||
        character.age != null ||
        character.role != null;

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Character Details',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (character.role != null)
                ComicRibbonTag(
                  label: character.role!.name.toUpperCase(),
                  backgroundColor: AppColors.comicTeal,
                  foregroundColor: colorScheme.onPrimary,
                ),
            ],
          ),
          if (character.age != null || character.status != null) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: <Widget>[
                if (character.age != null)
                  _MiniMetaTag(
                    label: 'Age ${character.age}',
                    icon: Icons.cake_outlined,
                  ),
                if (character.status != null)
                  _MiniMetaTag(
                    label: character.status!.name.toUpperCase(),
                    icon: Icons.info_outline_rounded,
                  ),
              ],
            ),
          ],
          if (!hasAnyDetail) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'No additional character details yet.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (shortDescription != null &&
              shortDescription.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              shortDescription,
              style: textTheme.bodySmall,
            ),
          ],
          if (backstory != null && backstory.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.noirSurfaceAlt
                    : AppColors.panelSurfaceAlt,
                border: Border.all(
                  color: colorScheme.outline,
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'BACKSTORY',
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AppColors.comicTeal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    backstory,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
          if (appearance.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            _CharacterAttributesCard(
              title: 'APPEARANCE',
              accentColor: AppColors.comicYellow,
              attributes: appearance,
            ),
          ],
          if (personality.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            _CharacterAttributesCard(
              title: 'PERSONALITY',
              accentColor: AppColors.comicCyan,
              attributes: personality,
            ),
          ],
        ],
      ),
    );
  }
}

class _CharacterAttributesCard extends StatelessWidget {
  const _CharacterAttributesCard({
    required this.title,
    required this.accentColor,
    required this.attributes,
  });

  final String title;
  final Color accentColor;
  final Map<String, dynamic> attributes;

  static String _formatKey(String raw) {
    final List<String> words = raw
        .replaceAll('_', ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    return words
        .map((String w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  static String _formatValue(dynamic value) {
    if (value == null) return '';
    if (value is List) {
      return value
          .map((dynamic e) => e?.toString().trim() ?? '')
          .where((String s) => s.isNotEmpty)
          .join(', ');
    }
    return value.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<({String key, String value})> entries = attributes.entries
        .map((MapEntry<String, dynamic> e) => (
              key: _formatKey(e.key),
              value: _formatValue(e.value),
            ))
        .where((({String key, String value}) e) =>
            e.key.isNotEmpty && e.value.isNotEmpty)
        .toList();

    if (entries.isEmpty) return const SizedBox.shrink();

    return ComicPanel(
      padding: const EdgeInsets.all(10),
      shadowOffset: const Offset(2, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ComicRibbonTag(
            label: title,
            backgroundColor: accentColor,
            foregroundColor: AppColors.inkBlack,
          ),
          const SizedBox(height: 8),
          ...entries.map((({String key, String value}) entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: RichText(
                text: TextSpan(
                  style: textTheme.bodySmall,
                  children: <InlineSpan>[
                    TextSpan(
                      text: '${entry.key}: ',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: entry.value),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SceneDetailsSection extends StatelessWidget {
  const _SceneDetailsSection({
    required this.scene,
    required this.characterNamesById,
  });

  final SceneRead scene;
  final Map<String, String> characterNamesById;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    final String? synopsis = scene.synopsis?.trim();
    final String? tone = scene.emotionalTone?.trim();
    final String? continuity = scene.continuityNotes?.trim();

    final List<ComicPanelRead> panels = List<ComicPanelRead>.from(
      scene.page?.panels ?? const <ComicPanelRead>[],
    )..sort(
        (ComicPanelRead a, ComicPanelRead b) =>
            (a.panelNumber ?? 0).compareTo(b.panelNumber ?? 0),
      );

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Scene Details',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (tone != null && tone.isNotEmpty)
                ComicRibbonTag(
                  label: tone.toUpperCase(),
                  backgroundColor: AppColors.comicCyan,
                  foregroundColor: AppColors.inkBlack,
                ),
            ],
          ),
          if (synopsis != null && synopsis.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              synopsis,
              style: textTheme.bodySmall,
            ),
          ],
          if (continuity != null && continuity.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.noirSurfaceAlt
                    : AppColors.panelSurfaceAlt,
                border: Border.all(
                  color: colorScheme.outline,
                  width: 1.5,
                ),
              ),
              child: Text(
                'Continuity: $continuity',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Panels (${panels.length})',
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          if (panels.isEmpty)
            Text(
              'No panel breakdown available for this scene.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            )
          else
            ...List<Widget>.generate(panels.length, (int index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == panels.length - 1 ? 0 : 10,
                ),
                child: _PanelDetailCard(
                  panel: panels[index],
                  fallbackNumber: index + 1,
                  characterNamesById: characterNamesById,
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _PanelDetailCard extends StatelessWidget {
  const _PanelDetailCard({
    required this.panel,
    required this.fallbackNumber,
    required this.characterNamesById,
  });

  final ComicPanelRead panel;
  final int fallbackNumber;
  final Map<String, String> characterNamesById;

  String _resolveCharacter(String idOrName) {
    return characterNamesById[idOrName] ?? idOrName;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;

    final int number = panel.panelNumber ?? fallbackNumber;
    final String? description = panel.description?.trim();
    final String? cameraAngle = panel.cameraAngle?.trim();
    final String? cameraDistance = panel.cameraDistance?.trim();
    final List<String> charactersPresent = (panel.charactersPresent ??
            const <String>[])
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .map(_resolveCharacter)
        .toList();
    final List<String> actions = (panel.actions ?? const <String>[])
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .toList();
    final List<PanelDialogueRead> dialogues = List<PanelDialogueRead>.from(
      panel.dialogue ?? const <PanelDialogueRead>[],
    )..sort(
        (PanelDialogueRead a, PanelDialogueRead b) =>
            (a.sequenceNumber ?? 0).compareTo(b.sequenceNumber ?? 0),
      );

    return ComicPanel(
      padding: const EdgeInsets.all(10),
      shadowOffset: const Offset(2, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ComicRibbonTag(
                label: 'PANEL $number',
                backgroundColor: AppColors.comicYellow,
                foregroundColor: AppColors.inkBlack,
              ),
              const SizedBox(width: 6),
              if (cameraDistance != null && cameraDistance.isNotEmpty)
                _MiniMetaTag(label: cameraDistance),
              if (cameraAngle != null && cameraAngle.isNotEmpty) ...<Widget>[
                const SizedBox(width: 4),
                _MiniMetaTag(label: cameraAngle),
              ],
            ],
          ),
          if (description != null && description.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              description,
              style: textTheme.bodySmall,
            ),
          ],
          if (charactersPresent.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: charactersPresent
                  .map((String name) => _MiniMetaTag(
                        label: name,
                        icon: Icons.person_outline_rounded,
                      ))
                  .toList(),
            ),
          ],
          if (actions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            ...actions.map(
              (String action) => Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '• $action',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
          if (dialogues.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            ...dialogues.map((PanelDialogueRead d) {
              final String? text = d.text?.trim();
              if (text == null || text.isEmpty) {
                return const SizedBox.shrink();
              }
              final String speaker = (d.characterId != null &&
                      d.characterId!.isNotEmpty)
                  ? _resolveCharacter(d.characterId!)
                  : (d.dialogueType?.trim().isNotEmpty == true
                      ? d.dialogueType!.trim().toUpperCase()
                      : 'DIALOGUE');
              final String? typeTag = d.dialogueType?.trim();

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.noirSurfaceAlt
                      : AppColors.panelSurfaceAlt,
                  border: Border.all(
                    color: colorScheme.outline,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          speaker,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppColors.comicTeal,
                          ),
                        ),
                        if (typeTag != null &&
                            typeTag.isNotEmpty &&
                            typeTag.toUpperCase() != speaker) ...<Widget>[
                          const SizedBox(width: 6),
                          Text(
                            '(${typeTag.toLowerCase()})',
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '"$text"',
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _MiniMetaTag extends StatelessWidget {
  const _MiniMetaTag({
    required this.label,
    this.icon,
  });

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border.all(
          color: theme.colorScheme.outline,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 11, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _ExportPdfButton extends StatelessWidget {
  const _ExportPdfButton({
    required this.renderedCount,
    required this.isExporting,
    required this.onTap,
  });

  final int renderedCount;
  final bool isExporting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ComicPanel(
      onTap: isExporting ? null : onTap,
      color: AppColors.comicYellow,
      shadowOffset: const Offset(2, 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (isExporting)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.inkBlack,
              ),
            )
          else
            const Icon(
              Icons.picture_as_pdf_rounded,
              size: 15,
              color: AppColors.inkBlack,
            ),
          const SizedBox(width: 6),
          Text(
            isExporting ? 'Exporting...' : 'Export PDF ($renderedCount)',
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.inkBlack,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}


