import 'package:flutter/material.dart';

import '../../../core/design/design.dart';

/// Shared neo-brutalist comic scaffold used by auth screens (Login & Register),
/// featuring a curved teal header, yellow nameplate, and decorative pop circles.
class ComicAuthScaffold extends StatelessWidget {
  const ComicAuthScaffold({
    super.key,
    required this.subtitle,
    required this.child,
  });

  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          const Positioned(
            right: -26,
            top: 250,
            child: _AuthPopCircle(size: 68, color: AppColors.comicBlue),
          ),
          const Positioned(
            left: -28,
            top: 390,
            child: _AuthPopCircle(size: 64, color: AppColors.comicPurple),
          ),
          const Positioned(
            right: 24,
            bottom: -24,
            child: _AuthPopCircle(size: 58, color: AppColors.comicCoral),
          ),
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _CurvedComicHeader(
                  subtitle: subtitle,
                  borderColor: borderColor,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  child: child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CurvedComicHeader extends StatelessWidget {
  const _CurvedComicHeader({
    required this.subtitle,
    required this.borderColor,
  });

  final String subtitle;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        ClipPath(
          clipper: _BottomArcClipper(),
          child: Container(
            width: double.infinity,
            color: AppColors.comicTeal,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.comicYellow,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.inkBlack,
                            width: 2,
                          ),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: AppColors.inkBlack,
                              offset: Offset(2, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.auto_stories_rounded,
                          size: 28,
                          color: AppColors.inkBlack,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ComicPanel(
                    color: AppColors.comicYellow,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shadowOffset: const Offset(4, 4),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'StoryLua Comics',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(
                                color: AppColors.inkBlack,
                                letterSpacing: 1.2,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.inkBlack,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _BottomArcBorderPainter(color: borderColor),
            ),
          ),
        ),
        const Positioned(
          left: 14,
          top: 46,
          child: _AuthPopCircle(size: 26, color: AppColors.comicCoral),
        ),
        const Positioned(
          right: 18,
          top: 38,
          child: _AuthPopCircle(size: 44, color: AppColors.comicYellow),
        ),
      ],
    );
  }
}

class _BottomArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path()
      ..lineTo(0, size.height - 28)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 24,
        size.width,
        size.height - 28,
      )
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _BottomArcBorderPainter extends CustomPainter {
  const _BottomArcBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final Path path = Path()
      ..moveTo(0, size.height - 28)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 24,
        size.width,
        size.height - 28,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BottomArcBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _AuthPopCircle extends StatelessWidget {
  const _AuthPopCircle({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.inkBlack, width: 2),
        ),
      ),
    );
  }
}

/// Sharp ink-bordered text field with a bold label above it, matching the
/// Chameleon Comics auth screen pattern.
class ComicLabeledTextField extends StatelessWidget {
  const ComicLabeledTextField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.suffixIcon,
    this.prefixText,
  });

  final String label;
  final String hintText;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    const OutlineInputBorder sharpBorder = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: AppColors.inkBlack, width: 2),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: isDark ? AppColors.comicYellow : AppColors.inkBlack,
                offset: const Offset(3, 3),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            validator: validator,
            decoration: InputDecoration(
              hintText: hintText,
              filled: true,
              fillColor:
                  isDark ? AppColors.noirSurface : AppColors.panelSurface,
              prefixIcon: prefixText == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 14, right: 4),
                      child: Text(
                        prefixText!,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
              prefixIconConstraints: prefixText == null
                  ? null
                  : const BoxConstraints(minWidth: 0, minHeight: 0),
              suffixIcon: suffixIcon,
              border: sharpBorder.copyWith(
                borderSide: BorderSide(color: borderColor, width: 2),
              ),
              enabledBorder: sharpBorder.copyWith(
                borderSide: BorderSide(color: borderColor, width: 2),
              ),
              focusedBorder: sharpBorder.copyWith(
                borderSide: const BorderSide(
                  color: AppColors.comicBlue,
                  width: 2.5,
                ),
              ),
              errorBorder: sharpBorder.copyWith(
                borderSide: const BorderSide(
                  color: AppColors.error,
                  width: 2,
                ),
              ),
              focusedErrorBorder: sharpBorder.copyWith(
                borderSide: const BorderSide(
                  color: AppColors.error,
                  width: 2.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Primary blue rectangular CTA button with a white circular arrow icon on the
/// right, matching the Chameleon Comics "Log in ->" button.
class ComicAuthSubmitButton extends StatelessWidget {
  const ComicAuthSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.comicBlue,
          border: Border.all(color: borderColor, width: 2),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: AppColors.inkBlack,
              offset: Offset(4, 4),
            ),
          ],
        ),
        child: isLoading
            ? const Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.panelSurface,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.panelSurface,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: AppColors.panelSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.inkBlack, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.inkBlack,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Secondary white rectangular switch-auth button (e.g. "Don't have an account? Register!").
class ComicAuthSwitchButton extends StatelessWidget {
  const ComicAuthSwitchButton({
    super.key,
    required this.prefixText,
    required this.actionText,
    required this.onPressed,
  });

  final String prefixText;
  final String actionText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ComicPanel(
      onTap: onPressed,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      shadowOffset: const Offset(3, 3),
      child: Center(
        child: Text.rich(
          TextSpan(
            text: '$prefixText ',
            style: Theme.of(context).textTheme.bodyMedium,
            children: <InlineSpan>[
              TextSpan(
                text: actionText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      decoration: TextDecoration.underline,
                    ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

