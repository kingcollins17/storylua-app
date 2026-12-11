import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/models/models.dart';
import '../controllers/create_story_controller.dart';

/// Screen for starting a new comic story by entering an optional title,
/// required initial idea, and choosing between Guided and Advanced modes.
class CreateStoryScreen extends ConsumerStatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  ConsumerState<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends ConsumerState<CreateStoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _ideaController = TextEditingController();
  CreationMode _selectedMode = CreationMode.guided;

  @override
  void dispose() {
    _titleController.dispose();
    _ideaController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    ref.read(createStoryControllerProvider.notifier).createStory(
          title: _titleController.text,
          initialIdea: _ideaController.text,
          creationMode: _selectedMode,
          onSuccess: _handleSuccess,
          onError: _handleError,
        );
  }

  void _handleSuccess() {
    if (!mounted) return;
    final storyId = ref.read(createStoryControllerProvider).value;
    if (storyId == null || storyId.isEmpty) return;

    final title = _titleController.text.trim();
    final idea = _ideaController.text.trim();
    final initialQuery = title.isNotEmpty
        ? 'Let\'s start building my comic "$title". Here is my initial idea: $idea'
        : 'Let\'s start building my comic. Here is my initial idea: $idea';

    context.goNamed(
      AppRoutes.studioName,
      pathParameters: {'storyId': storyId},
      queryParameters: {'initialQuery': initialQuery},
    );
  }

  void _handleError(Object error) {
    if (!mounted) return;
    context.showComicFlushbar(
      message: error.toString(),
      type: ComicMessageType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCreating = ref.watch(
      createStoryControllerProvider.select((s) => s.isLoading),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Scaffold(
      body: Column(
        children: [
          _CreateStoryTopBar(
            borderColor: borderColor,
            onBackTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            },
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Story Title (Optional)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Leave blank to start as "Untitled Story".',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    _ComicTextField(
                      controller: _titleController,
                      borderColor: borderColor,
                      enabled: !isCreating,
                      hintText: 'Untitled Story',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Initial Idea',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Share the core premise, hero, or setting for your comic.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    _ComicTextField(
                      controller: _ideaController,
                      borderColor: borderColor,
                      enabled: !isCreating,
                      hintText:
                          'e.g. A rookie courier in Neo-Tokyo discovers a mask that rewinds time by 10 seconds...',
                      maxLines: 4,
                      minLines: 3,
                      textInputAction: TextInputAction.newline,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an initial idea.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Creation Mode',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 10),
                    _ModeOptionCard(
                      title: 'Guided Mode',
                      subtitle:
                          'Step-by-step AI collaboration for concept, characters, and panels.',
                      badge: 'RECOMMENDED',
                      icon: Icons.assistant_rounded,
                      accentColor: AppColors.comicTeal,
                      isSelected: _selectedMode == CreationMode.guided,
                      onTap: isCreating
                          ? null
                          : () => setState(
                                () => _selectedMode = CreationMode.guided,
                              ),
                    ),
                    const SizedBox(height: 12),
                    _ModeOptionCard(
                      title: 'Advanced Mode',
                      subtitle:
                          'Full creative control with direct editing and faster AI execution.',
                      badge: 'COMING SOON',
                      icon: Icons.bolt_rounded,
                      accentColor: AppColors.comicPurple,
                      isSelected: false,
                      isDisabled: true,
                      onTap: null,
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: ComicPillButton(
                        label:
                            isCreating ? 'Creating Comic...' : 'Enter Studio',
                        icon: isCreating
                            ? Icons.hourglass_top_rounded
                            : Icons.auto_awesome_outlined,
                        backgroundColor: AppColors.comicYellow,
                        foregroundColor: AppColors.inkBlack,
                        onPressed: isCreating ? null : _submit,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateStoryTopBar extends StatelessWidget {
  const _CreateStoryTopBar({
    required this.borderColor,
    required this.onBackTap,
  });

  final Color borderColor;
  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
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
          children: [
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
            const SizedBox(width: 12),
            Expanded(
              child: ComicPanel(
                color: AppColors.comicYellow,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shadowOffset: const Offset(3, 3),
                child: Text(
                  'New Comic',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.inkBlack,
                        fontWeight: FontWeight.w900,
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

class _ComicTextField extends StatelessWidget {
  const _ComicTextField({
    required this.controller,
    required this.borderColor,
    required this.enabled,
    required this.hintText,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.validator,
  });

  final TextEditingController controller;
  final Color borderColor;
  final bool enabled;
  final String hintText;
  final TextInputAction? textInputAction;
  final int maxLines;
  final int? minLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    const baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: AppColors.inkBlack, width: 2),
    );

    return TextFormField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines,
      minLines: minLines,
      textInputAction: textInputAction,
      validator: validator,
      decoration: InputDecoration(
        hintText: hintText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: baseBorder.copyWith(
          borderSide: BorderSide(color: borderColor, width: 2),
        ),
        enabledBorder: baseBorder.copyWith(
          borderSide: BorderSide(color: borderColor, width: 2),
        ),
        focusedBorder: baseBorder.copyWith(
          borderSide: const BorderSide(
            color: AppColors.comicBlue,
            width: 2.5,
          ),
        ),
        errorBorder: baseBorder.copyWith(
          borderSide: const BorderSide(
            color: AppColors.comicRed,
            width: 2,
          ),
        ),
        focusedErrorBorder: baseBorder.copyWith(
          borderSide: const BorderSide(
            color: AppColors.comicRed,
            width: 2.5,
          ),
        ),
      ),
    );
  }
}

class _ModeOptionCard extends StatelessWidget {
  const _ModeOptionCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
    this.isDisabled = false,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? AppColors.chalkMuted : AppColors.inkMuted;
    final effectiveAccent = isDisabled ? mutedColor : accentColor;
    final effectiveSelected = isSelected && !isDisabled;

    final panel = ComicPanel(
      onTap: isDisabled ? null : onTap,
      color: effectiveSelected
          ? AppColors.comicYellow
          : (isDisabled
              ? (isDark ? AppColors.noirSurface : Colors.grey.shade200)
              : null),
      padding: const EdgeInsets.all(14),
      shadowOffset: isDisabled
          ? const Offset(1, 1)
          : Offset(effectiveSelected ? 4 : 2, effectiveSelected ? 4 : 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: effectiveAccent,
              border: Border.all(
                color: isDisabled ? mutedColor : AppColors.inkBlack,
                width: 2,
              ),
            ),
            child: Icon(icon, color: AppColors.panelSurface, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: isDisabled
                                  ? mutedColor
                                  : (effectiveSelected
                                      ? AppColors.inkBlack
                                      : null),
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ComicRibbonTag(
                      label: badge,
                      backgroundColor: effectiveAccent,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDisabled
                            ? mutedColor
                            : (effectiveSelected ? AppColors.inkBlack : null),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            effectiveSelected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: isDisabled
                ? mutedColor
                : (effectiveSelected ? AppColors.inkBlack : null),
          ),
        ],
      ),
    );

    if (!isDisabled) return panel;
    return Opacity(opacity: 0.6, child: panel);
  }
}
