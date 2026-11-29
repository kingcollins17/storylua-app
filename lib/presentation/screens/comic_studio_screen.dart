import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';

/// Chat-driven AI studio screen where users flesh out story details with an
/// AI agent that incrementally builds the structured comic blueprint.
class ComicStudioScreen extends StatefulWidget {
  const ComicStudioScreen({super.key});

  @override
  State<ComicStudioScreen> createState() => _ComicStudioScreenState();
}

class _ComicStudioScreenState extends State<ComicStudioScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _comicTitle = 'Untitled Issue #1';
  String _genre = 'Sci-Fi';
  final List<String> _characters = <String>['Nova (Hero)'];
  final List<String> _panels = <String>[
    'Panel 1: Rooftop skyline at dusk',
  ];
  bool _isAgentTyping = false;

  late final List<_StudioMessage> _messages = <_StudioMessage>[
    const _StudioMessage(
      isUser: false,
      text:
          'Welcome to the Ink Lab! Tell me your hero, setting, or plot twist, '
          'and I will build your comic structure panel by panel.',
      extractedUpdates: <String>[
        'Genre: Sci-Fi',
        'Hero: Nova',
        'Panel 1 initialized',
      ],
    ),
  ];

  static const List<String> _quickPrompts = <String>[
    'Add a villain',
    'Set neon city',
    'Add Panel 2',
    'Plot twist',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage([String? presetText]) {
    final String text = (presetText ?? _messageController.text).trim();
    if (text.isEmpty || _isAgentTyping) {
      return;
    }

    if (presetText == null) {
      _messageController.clear();
    }

    setState(() {
      _messages.add(_StudioMessage(isUser: true, text: text));
      _isAgentTyping = true;
    });
    _scrollToBottom();

    Future<void>.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      final _AgentUpdateResult result = _applyAgentStructureUpdate(text);
      setState(() {
        _isAgentTyping = false;
        _messages.add(
          _StudioMessage(
            isUser: false,
            text: result.reply,
            extractedUpdates: result.updates,
          ),
        );
      });
      _scrollToBottom();
    });
  }

  _AgentUpdateResult _applyAgentStructureUpdate(String input) {
    final String lower = input.toLowerCase();
    final List<String> updates = <String>[];

    if (lower.contains('villain') || lower.contains('antagonist')) {
      const String villain = 'Dr. Vex (Villain)';
      if (!_characters.contains(villain)) {
        _characters.add(villain);
      }
      updates.add('+ Character: Dr. Vex');
    }

    if (lower.contains('city') || lower.contains('neon')) {
      _comicTitle = 'Neon Horizon #1';
      _genre = 'Cyberpunk';
      updates.add('Title: $_comicTitle');
    }

    if (lower.contains('panel') || lower.contains('twist') || updates.isEmpty) {
      final int nextNumber = _panels.length + 1;
      final String summary = input.length > 42
          ? '${input.substring(0, 42)}...'
          : input;
      _panels.add('Panel $nextNumber: $summary');
      updates.add('+ Panel $nextNumber added');
    }

    return _AgentUpdateResult(
      reply: 'Got it! I updated your comic blueprint with ${updates.join(', ')}. '
          'What happens next?',
      updates: updates,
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
      builder: (BuildContext context) {
        return _ComicBlueprintSheet(
          title: _comicTitle,
          genre: _genre,
          characters: _characters,
          panels: _panels,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Scaffold(
      body: Column(
        children: <Widget>[
          _StudioTopBar(
            borderColor: borderColor,
            isTyping: _isAgentTyping,
            onBackTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            },
            onBlueprintTap: _openBlueprintSheet,
          ),
          _BlueprintStatusStrip(
            title: _comicTitle,
            characterCount: _characters.length,
            panelCount: _panels.length,
            onTap: _openBlueprintSheet,
          ),
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              itemCount: _messages.length + (_isAgentTyping ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (BuildContext context, int index) {
                if (_isAgentTyping && index == _messages.length) {
                  return const _AgentTypingBubble();
                }
                return _StudioMessageBubble(message: _messages[index]);
              },
            ),
          ),
          _PromptSuggestionBar(
            prompts: _quickPrompts,
            onPromptTap: _sendMessage,
          ),
          _ComicMessageComposer(
            controller: _messageController,
            borderColor: borderColor,
            isSending: _isAgentTyping,
            onSend: () => _sendMessage(),
          ),
        ],
      ),
    );
  }
}

class _StudioMessage {
  const _StudioMessage({
    required this.isUser,
    required this.text,
    this.extractedUpdates = const <String>[],
  });

  final bool isUser;
  final String text;
  final List<String> extractedUpdates;
}

class _AgentUpdateResult {
  const _AgentUpdateResult({
    required this.reply,
    required this.updates,
  });

  final String reply;
  final List<String> updates;
}

class _StudioTopBar extends StatelessWidget {
  const _StudioTopBar({
    required this.borderColor,
    required this.isTyping,
    required this.onBackTap,
    required this.onBlueprintTap,
  });

  final Color borderColor;
  final bool isTyping;
  final VoidCallback onBackTap;
  final VoidCallback onBlueprintTap;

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
            const SizedBox(width: 12),
            Expanded(
              child: ComicPanel(
                color: AppColors.comicYellow,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shadowOffset: const Offset(3, 3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Comic Studio',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.inkBlack,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    ComicRibbonTag(
                      label: isTyping ? 'INKING...' : 'AI READY',
                      backgroundColor:
                          isTyping ? AppColors.comicRed : AppColors.success,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onBlueprintTap,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.panelSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.inkBlack, width: 2),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: AppColors.inkBlack,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.view_quilt_outlined,
                  size: 20,
                  color: AppColors.inkBlack,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlueprintStatusStrip extends StatelessWidget {
  const _BlueprintStatusStrip({
    required this.title,
    required this.characterCount,
    required this.panelCount,
    required this.onTap,
  });

  final String title;
  final int characterCount;
  final int panelCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? AppColors.noirSurfaceAlt : AppColors.panelSurfaceAlt;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return InkWell(
      onTap: onTap,
      child: Container(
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
            const Icon(
              Icons.auto_stories_rounded,
              size: 18,
              color: AppColors.comicRed,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$title  •  $characterCount chars  •  $panelCount panels',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Inspect',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    decoration: TextDecoration.underline,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioMessageBubble extends StatelessWidget {
  const _StudioMessageBubble({required this.message});

  final _StudioMessage message;

  @override
  Widget build(BuildContext context) {
    final bool isUser = message.isUser;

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
                Text(
                  message.text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isUser ? AppColors.panelSurface : null,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (message.extractedUpdates.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: message.extractedUpdates
                        .map(
                          (String update) => ComicRibbonTag(
                            label: update,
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
}

class _AgentTypingBubble extends StatelessWidget {
  const _AgentTypingBubble();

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
            'Structuring comic panels...',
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

class _PromptSuggestionBar extends StatelessWidget {
  const _PromptSuggestionBar({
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
          return ComicPanel(
            onTap: () => onPromptTap(prompts[index]),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shadowOffset: const Offset(2, 2),
            child: Center(
              child: Text(
                prompts[index],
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

class _ComicMessageComposer extends StatelessWidget {
  const _ComicMessageComposer({
    required this.controller,
    required this.borderColor,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final Color borderColor;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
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
            GestureDetector(
              onTap: isSending ? null : onSend,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.comicYellow,
                  border: Border.all(color: borderColor, width: 2),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: AppColors.inkBlack,
                      offset: Offset(3, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: AppColors.inkBlack,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComicBlueprintSheet extends StatelessWidget {
  const _ComicBlueprintSheet({
    required this.title,
    required this.genre,
    required this.characters,
    required this.panels,
  });

  final String title;
  final String genre;
  final List<String> characters;
  final List<String> panels;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        isDark ? AppColors.noirBackground : AppColors.paperBackground;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Container(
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Comic Data Structure',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                ComicRibbonTag(
                  label: genre,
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
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.inkBlack,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Characters (${characters.length})',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: characters
                  .map(
                    (String character) => ComicPanel(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      shadowOffset: const Offset(2, 2),
                      child: Text(
                        character,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            Text(
              'Panels (${panels.length})',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            ...panels.map(
              (String panel) => Padding(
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
                          panel,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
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

