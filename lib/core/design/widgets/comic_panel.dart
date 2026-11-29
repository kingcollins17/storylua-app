import 'package:flutter/material.dart';

import '../app_colors.dart';

/// Reusable 3D press-down wrapper for any tappable neo-brutalist widget.
///
/// Translates the child down-right by [shadowOffset] while pressed so it feels
/// pushed into the page. Use [ComicPressable.builder] when the child also needs
/// `isPressed` to collapse its own [BoxShadow] offset to [Offset.zero].
class ComicPressable extends StatefulWidget {
  const ComicPressable({
    super.key,
    required Widget child,
    this.onTap,
    this.shadowOffset = const Offset(3, 3),
    this.duration = const Duration(milliseconds: 70),
  })  : _child = child,
        _builder = null;

  const ComicPressable.builder({
    super.key,
    required Widget Function(BuildContext context, bool isPressed) builder,
    this.onTap,
    this.shadowOffset = const Offset(3, 3),
    this.duration = const Duration(milliseconds: 70),
  })  : _builder = builder,
        _child = null;

  final Widget? _child;
  final Widget Function(BuildContext context, bool isPressed)? _builder;
  final VoidCallback? onTap;
  final Offset shadowOffset;
  final Duration duration;

  @override
  State<ComicPressable> createState() => _ComicPressableState();
}

class _ComicPressableState extends State<ComicPressable> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onTap != null;
    final pressed = isInteractive && _isPressed;
    final dx = pressed ? widget.shadowOffset.dx : 0.0;
    final dy = pressed ? widget.shadowOffset.dy : 0.0;

    final content = AnimatedContainer(
      duration: widget.duration,
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(dx, dy, 0),
      child: widget._builder != null
          ? widget._builder!(context, pressed)
          : widget._child,
    );

    if (!isInteractive) return content;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: content,
    );
  }
}

/// A comic-book panel container with a crisp ink outline, hard offset shadow,
/// and a 3D press-down effect when [onTap] is provided.
class ComicPanel extends StatelessWidget {
  const ComicPanel({
    super.key,
    required this.child,
    this.color,
    this.gradient,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 0,
    this.borderWidth = 2.0,
    this.shadowOffset = const Offset(4, 4),
    this.onTap,
  });

  final Widget child;
  final Color? color;
  final Gradient? gradient;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double borderWidth;
  final Offset shadowOffset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.chalkWhite : AppColors.inkBlack;
    final shadowColor = isDark ? AppColors.comicYellow : AppColors.inkBlack;
    final resolvedColor =
        color ?? (isDark ? AppColors.noirSurface : AppColors.panelSurface);

    return _ComicPressableBox(
      onTap: onTap,
      padding: padding,
      color: gradient == null ? resolvedColor : null,
      gradient: gradient,
      borderRadius: borderRadius,
      borderColor: borderColor,
      borderWidth: borderWidth,
      shadowColor: shadowColor,
      shadowOffset: shadowOffset,
      child: child,
    );
  }
}

/// A chunky comic-styled pill button with an ink border, hard drop shadow,
/// and a tactile 3D press-down effect.
class ComicPillButton extends StatelessWidget {
  const ComicPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = AppColors.comicYellow,
    this.foregroundColor = AppColors.inkBlack,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.fontSize = 14,
    this.borderRadius = 0,
    this.shadowOffset = const Offset(4, 4),
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final double borderRadius;
  final Offset shadowOffset;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return _ComicPressableBox(
      onTap: onPressed,
      padding: padding,
      color: backgroundColor,
      borderRadius: borderRadius,
      borderColor: borderColor,
      borderWidth: 2,
      shadowColor: AppColors.inkBlack,
      shadowOffset: shadowOffset,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: foregroundColor),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foregroundColor,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _ComicPressableBox extends StatelessWidget {
  const _ComicPressableBox({
    required this.child,
    required this.padding,
    required this.borderRadius,
    required this.borderColor,
    required this.borderWidth,
    required this.shadowColor,
    required this.shadowOffset,
    this.color,
    this.gradient,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color borderColor;
  final double borderWidth;
  final Color shadowColor;
  final Offset shadowOffset;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ComicPressable.builder(
      onTap: onTap,
      shadowOffset: shadowOffset,
      builder: (context, isPressed) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          curve: Curves.easeOut,
          padding: padding,
          decoration: BoxDecoration(
            color: color,
            gradient: gradient,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor,
              width: borderWidth,
            ),
            boxShadow: [
              BoxShadow(
                color: shadowColor,
                offset: isPressed ? Offset.zero : shadowOffset,
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// A small comic ribbon tag (e.g. "POPULAR", "BEST VALUE", "NEW!").
class ComicRibbonTag extends StatelessWidget {
  const ComicRibbonTag({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.comicRed,
    this.foregroundColor = AppColors.panelSurface,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.inkBlack, width: 1.5),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
      ),
    );
  }
}
