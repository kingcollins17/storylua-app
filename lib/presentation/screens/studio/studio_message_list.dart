import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/design.dart';
import '../../../core/models/models.dart';
import '../../controllers/comic_studio_controller.dart';
import '../../controllers/comic_studio_state.dart';

/// Scrollable list of AI studio conversation messages with pagination support
/// and an inline typing indicator when a request is in flight.
class StudioMessageList extends ConsumerWidget {
  const StudioMessageList({
    super.key,
    required this.storyId,
    required this.scrollController,
    required this.onLoadMore,
  });

  final String storyId;
  final ScrollController scrollController;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ({
      List<ConversationMessageRead> messages,
      bool isSending,
      bool hasMore,
      bool isLoadingMore,
    }) chatSlice = ref.watch(
      comicStudioControllerProvider(storyId).select(
        (AsyncValue<ComicStudioState> asyncState) {
          final ComicStudioState? value = asyncState.value;
          return (
            messages: value?.conversations ?? const <ConversationMessageRead>[],
            isSending: value?.isSendingMessage ?? false,
            hasMore: value?.hasMoreMessages ?? false,
            isLoadingMore: value?.isLoadingMoreMessages ?? false,
          );
        },
      ),
    );

    if (chatSlice.messages.isEmpty && !chatSlice.isSending) {
      return const _EmptyConversationState();
    }

    final int headerOffset = chatSlice.hasMore ? 1 : 0;
    final int typingCount = chatSlice.isSending ? 1 : 0;
    final int totalCount =
        headerOffset + chatSlice.messages.length + typingCount;

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      itemCount: totalCount,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (BuildContext context, int index) {
        if (chatSlice.hasMore && index == 0) {
          return _LoadMoreBanner(
            isLoading: chatSlice.isLoadingMore,
            onTap: onLoadMore,
          );
        }

        final int messageIndex = index - headerOffset;
        if (chatSlice.isSending && messageIndex == chatSlice.messages.length) {
          return const _AgentTypingBubble();
        }

        final ConversationMessageRead message =
            chatSlice.messages[messageIndex];
        return _StudioMessageBubble(
          key: ValueKey<String>(
            message.id ?? '${message.sequenceNumber ?? messageIndex}',
          ),
          message: message,
        );
      },
    );
  }
}

class _EmptyConversationState extends StatelessWidget {
  const _EmptyConversationState();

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
              const Icon(
                Icons.auto_awesome_rounded,
                size: 32,
                color: AppColors.comicTeal,
              ),
              const SizedBox(height: 10),
              Text(
                'Ink Lab Ready',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tell StoryLua AI about your hero, setting, or plot twist '
                'to start shaping your comic.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadMoreBanner extends StatelessWidget {
  const _LoadMoreBanner({
    required this.isLoading,
    required this.onTap,
  });

  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ComicPanel(
        onTap: isLoading ? null : onTap,
        color: AppColors.panelSurfaceAlt,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shadowOffset: const Offset(2, 2),
        child: Text(
          isLoading ? 'Loading older messages...' : 'Load older messages',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.inkBlack,
              ),
        ),
      ),
    );
  }
}

class _StudioMessageBubble extends StatelessWidget {
  const _StudioMessageBubble({
    super.key,
    required this.message,
  });

  final ConversationMessageRead message;

  @override
  Widget build(BuildContext context) {
    final bool isUser = message.role == ConversationRole.user;
    final String content = message.content ?? '';
    final List<String> tags = _extractTags(message.structuredData);

    return Row(
      mainAxisAlignment:
          isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (!isUser) ...<Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.comicYellow,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.inkBlack, width: 2),
            ),
            child: const Icon(
              Icons.bolt_rounded,
              size: 18,
              color: AppColors.inkBlack,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: ComicPanel(
            color: isUser ? AppColors.comicBlue : null,
            padding: const EdgeInsets.all(12),
            shadowOffset: const Offset(3, 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (!isUser) ...<Widget>[
                  Text(
                    'STORYLUA AI',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.comicTeal,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                  ),
                  const SizedBox(height: 4),
                ],
                if (isUser)
                  Text(
                    content,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.panelSurface,
                          fontWeight: FontWeight.w600,
                        ),
                  )
                else
                  _AiMarkdownContent(content: content),
                if (tags.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: tags
                        .map(
                          (String tag) => ComicRibbonTag(
                            label: tag,
                            backgroundColor: AppColors.comicYellow,
                            foregroundColor: AppColors.inkBlack,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static List<String> _extractTags(Map<String, dynamic>? structuredData) {
    if (structuredData == null || structuredData.isEmpty) {
      return const <String>[];
    }
    final dynamic updates = structuredData['updates'];
    if (updates is List) {
      return updates
          .whereType<String>()
          .where((String s) => s.trim().isNotEmpty)
          .toList();
    }
    return const <String>[];
  }
}

class _AiMarkdownContent extends StatelessWidget {
  const _AiMarkdownContent({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseBody = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.45,
    );

    return SelectionArea(
      child: MarkdownBody(
        data: content,
        styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
          p: baseBody,
          strong: baseBody?.copyWith(fontWeight: FontWeight.w900),
          listBullet: baseBody?.copyWith(fontWeight: FontWeight.w800),
          h1: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          h2: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          h3: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
          blockquoteDecoration: BoxDecoration(
            color: AppColors.panelSurfaceAlt,
            border: Border(
              left: BorderSide(color: AppColors.comicTeal, width: 3),
            ),
          ),
          codeblockDecoration: BoxDecoration(
            color: AppColors.panelSurfaceAlt,
            border: Border.all(color: AppColors.inkBlack, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _AgentTypingBubble extends StatefulWidget {
  const _AgentTypingBubble();

  @override
  State<_AgentTypingBubble> createState() => _AgentTypingBubbleState();
}

class _AgentTypingBubbleState extends State<_AgentTypingBubble> {
  static const List<String> _loadingPhrases = <String>[
    'Thinking...',
    'Working on it...',
    'On it...',
    'Crafting your story...',
    'Cooking up ideas...',
    'Putting pieces together...',
    'Sketching out thoughts...',
    'Brewing something good...',
  ];

  static final Random _random = Random();
  late final String _phrase;

  @override
  void initState() {
    super.initState();
    _phrase = _loadingPhrases[_random.nextInt(_loadingPhrases.length)];
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.comicYellow,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.inkBlack, width: 2),
          ),
          child: const Icon(
            Icons.bolt_rounded,
            size: 18,
            color: AppColors.inkBlack,
          ),
        ),
        const SizedBox(width: 8),
        ComicPanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shadowOffset: const Offset(3, 3),
          child: Text(
            _phrase,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ],
    );
  }
}

