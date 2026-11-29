import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design.dart';
import '../../../core/models/models.dart';
import '../../controllers/comic_studio_controller.dart';
import '../../controllers/comic_studio_state.dart';

/// Modal bottom sheet displaying the live [StoryFull] structure managed by
/// [ComicStudioController].
class ComicBlueprintSheet extends ConsumerWidget {
  const ComicBlueprintSheet({
    super.key,
    required this.storyId,
  });

  final String storyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StoryFull? story = ref.watch(
      comicStudioControllerProvider(storyId).select(
        (AsyncValue<ComicStudioState> asyncState) => asyncState.value?.story,
      ),
    );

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
                  final int panelCount = scene.page?.panels?.length ?? 0;
                  final String sceneTitle =
                      scene.title?.trim().isNotEmpty == true
                          ? scene.title!.trim()
                          : 'Scene ${scene.sceneNumber ?? ''}';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ComicPanel(
                      padding: const EdgeInsets.all(10),
                      shadowOffset: const Offset(2, 2),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.crop_square_rounded,
                            size: 16,
                            color: AppColors.comicRed,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '$sceneTitle ($panelCount panels)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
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

