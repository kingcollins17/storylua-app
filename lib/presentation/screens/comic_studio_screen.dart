import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/error_extensions.dart';
import '../controllers/comic_studio_controller.dart';
import '../controllers/comic_studio_state.dart';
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

  static const List<String> _quickPrompts = <String>[
    'Add a villain',
    'Set neon city',
    'Add Panel 2',
    'Plot twist',
  ];

  @override
  void initState() {
    super.initState();
    _setupInitialQueryListener();
  }

  void _setupInitialQueryListener() {
    final query = widget.initialQuery?.trim();
    if (widget.storyId.isEmpty || query == null || query.isEmpty) return;

    ref.listenManual<AsyncValue<ComicStudioState>>(
      comicStudioControllerProvider(widget.storyId),
      (previous, next) {
        if (_initialQuerySent || !next.hasValue) return;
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

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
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
              onBlueprintTap: () {},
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

    final ({bool isInitialLoading, Object? initialError}) loadPhase = ref.watch(
      comicStudioControllerProvider(widget.storyId).select(
        (AsyncValue<ComicStudioState> asyncState) => (
          isInitialLoading: asyncState.isLoading && !asyncState.hasValue,
          initialError:
              asyncState.hasError && !asyncState.hasValue ? asyncState.error : null,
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
            onBlueprintTap: _openBlueprintSheet,
          ),
          if (loadPhase.isInitialLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (loadPhase.initialError != null)
            Expanded(
              child: _StudioStatusView(
                icon: Icons.error_outline_rounded,
                title: 'Could Not Load Studio',
                message: loadPhase.initialError!.toReadableError(),
                actionLabel: 'Retry',
                onAction: _refreshStory,
              ),
            )
          else ...<Widget>[
            BlueprintStatusStrip(
              storyId: widget.storyId,
              onTap: _openBlueprintSheet,
            ),
            Expanded(
              child: StudioMessageList(
                storyId: widget.storyId,
                scrollController: _scrollController,
                onLoadMore: _loadMoreMessages,
              ),
            ),
            PromptSuggestionBar(
              prompts: _quickPrompts,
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
