import 'package:flutter/material.dart';

import '../app_colors.dart';

/// A comic-book panel container with a crisp ink outline and hard offset shadow.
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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;
    final Color shadowColor =
        isDark ? AppColors.comicYellow : AppColors.inkBlack;
    final Color resolvedColor =
        color ?? (isDark ? AppColors.noirSurface : AppColors.panelSurface);

    final Widget panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? resolvedColor : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: shadowColor,
            offset: shadowOffset,
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) {
      return panel;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: panel,
      ),
    );
  }
}

/// A chunky comic-styled pill button with an ink border and hard drop shadow.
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
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: AppColors.inkBlack,
              offset: Offset(3, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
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
      ),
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
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
            ),
      ),
    );
  }
}
