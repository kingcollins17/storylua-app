import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design.dart';
import '../../controllers/comic_studio_controller.dart';
import '../../controllers/comic_studio_state.dart';

/// Horizontal bar of quick prompt chips for Comic Studio.
class PromptSuggestionBar extends StatelessWidget {
  const PromptSuggestionBar({
    super.key,
    required this.prompts,
    required this.onPromptTap,
  });

  final List<String> prompts;
  final ValueChanged<String> onPromptTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: prompts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final String prompt = prompts[index];
          return ComicPanel(
            onTap: () => onPromptTap(prompt),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shadowOffset: const Offset(2, 2),
            child: Center(
              child: Text(
                prompt,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Bottom message composer bound to [ComicStudioController] sending state.
class ComicMessageComposer extends ConsumerWidget {
  const ComicMessageComposer({
    super.key,
    required this.storyId,
    required this.controller,
    required this.onSend,
  });

  final String storyId;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isSending = ref.watch(
      comicStudioControllerProvider(storyId).select(
        (AsyncValue<ComicStudioState> asyncState) =>
            asyncState.value?.isSendingMessage ?? false,
      ),
    );

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;
    final Color barBg =
        isDark ? AppColors.noirSurface : AppColors.panelSurface;

    const OutlineInputBorder sharpInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: AppColors.inkBlack, width: 2),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: barBg,
        border: Border(
          top: BorderSide(color: borderColor, width: 2.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isSending,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Describe a character, scene, or twist...',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: sharpInputBorder.copyWith(
                    borderSide: BorderSide(color: borderColor, width: 2),
                  ),
                  enabledBorder: sharpInputBorder.copyWith(
                    borderSide: BorderSide(color: borderColor, width: 2),
                  ),
                  focusedBorder: sharpInputBorder.copyWith(
                    borderSide: const BorderSide(
                      color: AppColors.comicBlue,
                      width: 2.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ComicPressable.builder(
              onTap: isSending ? null : onSend,
              shadowOffset: const Offset(3, 3),
              builder: (context, isPressed) => AnimatedOpacity(
                opacity: isSending ? 0.55 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 70),
                  curve: Curves.easeOut,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.comicYellow,
                    border: Border.all(color: borderColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.inkBlack,
                        offset: isPressed ? Offset.zero : const Offset(3, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    isSending
                        ? Icons.hourglass_top_rounded
                        : Icons.send_rounded,
                    color: AppColors.inkBlack,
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

