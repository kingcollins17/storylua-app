import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/error_extensions.dart';
import '../../core/models/models.dart';
import '../controllers/comic_studio_controller.dart';
import '../controllers/comic_studio_state.dart';
import '../widgets/ai_job_status_banner.dart';
import 'studio/comic_blueprint_sheet.dart';
import 'studio/studio_composer.dart';
import 'studio/studio_message_list.dart';
import 'studio/studio_top_bar.dart';

/// Chat-driven AI studio screen where users flesh out story details with an
/// AI agent that incrementally builds the structured comic blueprint.
class ComicStudioScreen extends ConsumerStatefulWidget {
  const ComicStudioScreen({
    super.key,
    required this.storyId,
    this.initialQuery,
  });

  /// The ID of the story being edited in Comic Studio.
  final String storyId;

  /// Optional initial prompt sent automatically to the AI once the studio
  /// finishes loading.
  final String? initialQuery;

  @override
  ConsumerState<ComicStudioScreen> createState() => _ComicStudioScreenState();
}

class _ComicStudioScreenState extends ConsumerState<ComicStudioScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _initialQuerySent = false;
  bool _hasScrolledOnLoad = false;

  @override
  void initState() {
    super.initState();
    _setupStudioListener();
  }

  void _setupStudioListener() {
    if (widget.storyId.isEmpty) return;

    final query = widget.initialQuery?.trim();
    ref.listenManual<AsyncValue<ComicStudioState>>(
      comicStudioControllerProvider(widget.storyId),
      (previous, next) {
        if (!next.hasValue) return;

        if (!_hasScrolledOnLoad) {
          _hasScrolledOnLoad = true;
          _scrollToBottom(animate: false);
        }

        if (!_initialQuerySent && query != null && query.isNotEmpty) {
          _initialQuerySent = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _scrollToBottom();
            _controller.chatAI(
              message: query,
              onSuccess: _scrollToBottom,
              onError: _showError,
            );
          });
        }
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  ComicStudioController get _controller =>
      ref.read(comicStudioControllerProvider(widget.storyId).notifier);

  void _sendMessage([String? presetText]) {
    final String text = (presetText ?? _messageController.text).trim();
    if (text.isEmpty) return;

    if (presetText == null) {
      _messageController.clear();
    }

    _scrollToBottom();
    _controller.chatAI(
      message: text,
      onSuccess: _scrollToBottom,
      onError: _showError,
    );
  }

  void _refreshStory() {
    _controller.refresh(
      onError: _showError,
    );
  }

  void _loadMoreMessages() {
    _controller.loadMoreMessages(
      onError: _showError,
    );
  }

  void _showError(Object error) {
    if (!mounted) return;
    context.showComicFlushbar(
      message: error.toString(),
      type: ComicMessageType.error,
    );
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final maxExtent = _scrollController.position.maxScrollExtent;
      if (animate) {
        _scrollController.animateTo(
          maxExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(maxExtent);
      }
    });
  }

  void _openBlueprintSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ComicBlueprintSheet(storyId: widget.storyId),
    );
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _confirmAndDeleteStory() async {
    final storyTitle = ref
            .read(comicStudioControllerProvider(widget.storyId))
            .value
            ?.story
            .title
            ?.trim() ??
        'this story';
    final displayTitle = storyTitle.isEmpty ? 'this story' : '"$storyTitle"';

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
                        'Delete Story?',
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
                  'Delete $displayTitle and all of its characters, scenes, and assets? This cannot be undone.',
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

    if (confirmed != true || !mounted) return;

    await _controller.deleteStory(
      onSuccess: () {
        if (!mounted) return;
        context.showComicToast(
          message: 'Story deleted.',
          type: ComicMessageType.success,
        );
        _handleBack();
      },
      onError: _showError,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.storyId.isEmpty) {
      return Scaffold(
        body: Column(
          children: <Widget>[
            StudioTopBar(
              storyId: widget.storyId,
              onBackTap: _handleBack,
              onRefreshTap: () {},
              onDonateTap: () => context.push(AppRoutes.donate),
            ),
            Expanded(
              child: _StudioStatusView(
                icon: Icons.auto_stories_outlined,
                title: 'No Story Selected',
                message: 'Open or create a story from Home to start editing.',
                actionLabel: 'Go Home',
                onAction: _handleBack,
              ),
            ),
          ],
        ),
      );
    }

    final ({
      bool isInitialLoading,
      Object? initialError,
      List<String> suggestedActions,
      List<StoryJob> activeJobs,
    }) studioSlice = ref.watch(
      comicStudioControllerProvider(widget.storyId).select(
        (AsyncValue<ComicStudioState> asyncState) => (
          isInitialLoading: asyncState.isLoading && !asyncState.hasValue,
          initialError:
              asyncState.hasError && !asyncState.hasValue ? asyncState.error : null,
          suggestedActions:
              asyncState.value?.suggestedActions ?? const <String>[],
          activeJobs: asyncState.value?.activeJobs ?? const <StoryJob>[],
        ),
      ),
    );

    return Scaffold(
      body: Column(
        children: <Widget>[
          StudioTopBar(
            storyId: widget.storyId,
            onBackTap: _handleBack,
            onRefreshTap: _refreshStory,
            onDeleteTap: _confirmAndDeleteStory,
            onDonateTap: () => context.push(AppRoutes.donate),
          ),
          if (studioSlice.isInitialLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (studioSlice.initialError != null)
            Expanded(
              child: _StudioStatusView(
                icon: Icons.error_outline_rounded,
                title: 'Could Not Load Studio',
                message: studioSlice.initialError!.toReadableError(),
                actionLabel: 'Retry',
                onAction: _refreshStory,
              ),
            )
          else ...<Widget>[
            BlueprintStatusStrip(
              storyId: widget.storyId,
              onTap: _openBlueprintSheet,
            ),
            if (studioSlice.activeJobs.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: StoryAiJobQueueBanner(
                  storyId: widget.storyId,
                  jobs: studioSlice.activeJobs,
                  compact: true,
                  onJobCompleted: (_) => _refreshStory(),
                  onDismissJob: _controller.dismissJob,
                ),
              ),
            Expanded(
              child: StudioMessageList(
                storyId: widget.storyId,
                scrollController: _scrollController,
                onLoadMore: _loadMoreMessages,
              ),
            ),
            if (studioSlice.suggestedActions.isNotEmpty)
              PromptSuggestionBar(
                prompts: studioSlice.suggestedActions,
                onPromptTap: _sendMessage,
              ),
            ComicMessageComposer(
              storyId: widget.storyId,
              controller: _messageController,
              onSend: () => _sendMessage(),
            ),
          ],
        ],
      ),
    );
  }
}

class _StudioStatusView extends StatelessWidget {
  const _StudioStatusView({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ComicPanel(
          padding: const EdgeInsets.all(20),
          shadowOffset: const Offset(4, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 36, color: AppColors.comicRed),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              ComicPillButton(
                label: actionLabel,
                backgroundColor: AppColors.comicYellow,
                foregroundColor: AppColors.inkBlack,
                onPressed: onAction,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
