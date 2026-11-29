import 'dart:async';

import 'package:flutter/material.dart';

import '../design/design.dart';

/// Visual variant for comic flushbars and toasts.
enum ComicMessageType {
  info,
  success,
  warning,
  error,
}

OverlayEntry? _activeComicOverlay;
Timer? _activeOverlayTimer;

void _dismissActiveComicOverlay() {
  _activeOverlayTimer?.cancel();
  _activeOverlayTimer = null;
  _activeComicOverlay?.remove();
  _activeComicOverlay = null;
}

/// [BuildContext] extensions for displaying neo-brutalist comic flushbars
/// and toasts.
extension ComicContextExtensions on BuildContext {
  /// Displays a full-width comic banner flushbar at the top (or bottom) of
  /// the screen with an ink border, hard offset shadow, and icon badge.
  void showComicFlushbar({
    required String message,
    String? title,
    ComicMessageType type = ComicMessageType.info,
    Duration duration = const Duration(seconds: 3),
    bool fromTop = true,
  }) {
    final OverlayState? overlay = Overlay.maybeOf(this);
    if (overlay == null) return;

    _dismissActiveComicOverlay();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => _ComicFlushbarOverlay(
        message: message,
        title: title,
        type: type,
        fromTop: fromTop,
        onDismiss: () {
          if (_activeComicOverlay == entry) {
            _dismissActiveComicOverlay();
          }
        },
      ),
    );

    _activeComicOverlay = entry;
    overlay.insert(entry);
    _activeOverlayTimer = Timer(duration, () {
      if (_activeComicOverlay == entry) {
        _dismissActiveComicOverlay();
      }
    });
  }

  /// Displays a compact comic-styled toast near the bottom of the screen.
  void showComicToast({
    required String message,
    ComicMessageType type = ComicMessageType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final OverlayState? overlay = Overlay.maybeOf(this);
    if (overlay == null) return;

    _dismissActiveComicOverlay();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => _ComicToastOverlay(
        message: message,
        type: type,
        onDismiss: () {
          if (_activeComicOverlay == entry) {
            _dismissActiveComicOverlay();
          }
        },
      ),
    );

    _activeComicOverlay = entry;
    overlay.insert(entry);
    _activeOverlayTimer = Timer(duration, () {
      if (_activeComicOverlay == entry) {
        _dismissActiveComicOverlay();
      }
    });
  }

  /// Shows a success comic flushbar.
  void showSuccessMessage(String message, {String? title}) =>
      showComicFlushbar(
        message: message,
        title: title,
        type: ComicMessageType.success,
      );

  /// Shows an error comic flushbar.
  void showErrorMessage(String message, {String? title}) => showComicFlushbar(
        message: message,
        title: title,
        type: ComicMessageType.error,
      );

  /// Shows a warning comic flushbar.
  void showWarningMessage(String message, {String? title}) =>
      showComicFlushbar(
        message: message,
        title: title,
        type: ComicMessageType.warning,
      );

  /// Shows an informational comic flushbar.
  void showInfoMessage(String message, {String? title}) => showComicFlushbar(
        message: message,
        title: title,
        type: ComicMessageType.info,
      );
}

class _ComicStyleSpec {
  const _ComicStyleSpec({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.badgeColor,
    required this.badgeText,
    required this.icon,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final Color badgeColor;
  final String badgeText;
  final IconData icon;

  static _ComicStyleSpec of(ComicMessageType type) {
    switch (type) {
      case ComicMessageType.success:
        return const _ComicStyleSpec(
          backgroundColor: AppColors.comicTeal,
          foregroundColor: AppColors.panelSurface,
          badgeColor: AppColors.comicYellow,
          badgeText: 'NICE!',
          icon: Icons.check_rounded,
        );
      case ComicMessageType.error:
        return const _ComicStyleSpec(
          backgroundColor: AppColors.comicRed,
          foregroundColor: AppColors.panelSurface,
          badgeColor: AppColors.comicYellow,
          badgeText: 'OOPS!',
          icon: Icons.priority_high_rounded,
        );
      case ComicMessageType.warning:
        return const _ComicStyleSpec(
          backgroundColor: AppColors.comicYellow,
          foregroundColor: AppColors.inkBlack,
          badgeColor: AppColors.comicCoral,
          badgeText: 'WAIT!',
          icon: Icons.warning_amber_rounded,
        );
      case ComicMessageType.info:
        return const _ComicStyleSpec(
          backgroundColor: AppColors.comicBlue,
          foregroundColor: AppColors.panelSurface,
          badgeColor: AppColors.comicYellow,
          badgeText: 'ZAP!',
          icon: Icons.bolt_rounded,
        );
    }
  }
}

class _ComicFlushbarOverlay extends StatefulWidget {
  const _ComicFlushbarOverlay({
    required this.message,
    required this.type,
    required this.fromTop,
    required this.onDismiss,
    this.title,
  });

  final String message;
  final String? title;
  final ComicMessageType type;
  final bool fromTop;
  final VoidCallback onDismiss;

  @override
  State<_ComicFlushbarOverlay> createState() => _ComicFlushbarOverlayState();
}

class _ComicFlushbarOverlayState extends State<_ComicFlushbarOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..forward();

  late final Animation<Offset> _slideAnimation = Tween<Offset>(
    begin: Offset(0, widget.fromTop ? -1 : 1),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _ComicStyleSpec spec = _ComicStyleSpec.of(widget.type);

    return Positioned(
      top: widget.fromTop ? 0 : null,
      bottom: widget.fromTop ? null : 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: !widget.fromTop,
        top: widget.fromTop,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SlideTransition(
            position: _slideAnimation,
            child: Material(
              color: Colors.transparent,
              child: ComicPanel(
                color: spec.backgroundColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                shadowOffset: const Offset(4, 4),
                onTap: widget.onDismiss,
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: spec.badgeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.inkBlack, width: 2),
                      ),
                      child: Icon(
                        spec.icon,
                        size: 18,
                        color: AppColors.inkBlack,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              ComicRibbonTag(
                                label: spec.badgeText,
                                backgroundColor: spec.badgeColor,
                                foregroundColor: AppColors.inkBlack,
                              ),
                              if (widget.title != null) ...<Widget>[
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    widget.title!,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: spec.foregroundColor,
                                          fontWeight: FontWeight.w900,
                                        ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.message,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: spec.foregroundColor,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: widget.onDismiss,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: AppColors.panelSurface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.inkBlack,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 15,
                          color: AppColors.inkBlack,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ComicToastOverlay extends StatefulWidget {
  const _ComicToastOverlay({
    required this.message,
    required this.type,
    required this.onDismiss,
  });

  final String message;
  final ComicMessageType type;
  final VoidCallback onDismiss;

  @override
  State<_ComicToastOverlay> createState() => _ComicToastOverlayState();
}

class _ComicToastOverlayState extends State<_ComicToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _ComicStyleSpec spec = _ComicStyleSpec.of(widget.type);

    return Positioned(
      bottom: 28,
      left: 24,
      right: 24,
      child: SafeArea(
        top: false,
        child: FadeTransition(
          opacity: _controller,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: ComicPanel(
                color: AppColors.inkBlack,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shadowOffset: const Offset(3, 3),
                onTap: widget.onDismiss,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: spec.badgeColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.chalkWhite,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        spec.icon,
                        size: 14,
                        color: AppColors.inkBlack,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.message,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.chalkWhite,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

