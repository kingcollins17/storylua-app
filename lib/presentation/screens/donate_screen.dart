import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';
import '../../core/extensions/context_extensions.dart';

/// Neo-brutalist comic-styled donation screen inviting users to support
/// StoryLua's evolution via Solana.
class DonateScreen extends StatefulWidget {
  const DonateScreen({super.key});

  /// Official StoryLua Solana wallet address (`txt/wallet.txt`).
  static const String solanaAddress =
      '4w5krg6wGNhdP8zhztUEoC2dUMViTqREK8g9uDtuE8Wc';

  @override
  State<DonateScreen> createState() => _DonateScreenState();
}

class _DonateScreenState extends State<DonateScreen> {
  bool _copied = false;
  Timer? _copiedResetTimer;

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyAddress() async {
    await Clipboard.setData(
      const ClipboardData(text: DonateScreen.solanaAddress),
    );
    if (!mounted) return;

    setState(() => _copied = true);
    _copiedResetTimer?.cancel();
    _copiedResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });

    context.showComicToast(
      message: 'Solana address copied to clipboard!',
      type: ComicMessageType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;
    final Color altSurface =
        isDark ? AppColors.noirSurfaceAlt : AppColors.panelSurfaceAlt;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Column(
        children: <Widget>[
          _DonateHeaderBar(borderColor: borderColor),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Hero vision panel
                  ComicPanel(
                    color: altSurface,
                    padding: const EdgeInsets.all(18),
                    shadowOffset: const Offset(5, 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const ComicRibbonTag(
                              label: 'BE PART OF THE VISION',
                              backgroundColor: AppColors.comicPurple,
                            ),
                            const Spacer(),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.comicRed,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.inkBlack,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.favorite_rounded,
                                size: 18,
                                color: AppColors.panelSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Help Bring StoryLua to Life',
                          style: textTheme.headlineLarge?.copyWith(
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'If you enjoy creating with StoryLua and want to see it evolve, you can be a part of bringing this vision to life by donating Solana (SOL) or Solana-based assets.',
                          style: textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Your donations go directly toward integrating more advanced generative AI models to bring all kinds of comics, characters, and worlds to life.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Wallet address & copy panel
                  ComicPanel(
                    padding: const EdgeInsets.all(16),
                    shadowOffset: const Offset(4, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const ComicRibbonTag(
                              label: 'SOLANA WALLET',
                              backgroundColor: AppColors.comicTeal,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'SOL & SPL Assets',
                              style: textTheme.labelMedium?.copyWith(
                                color: isDark
                                    ? AppColors.chalkMuted
                                    : AppColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.noirBackground
                                : AppColors.paperBackground,
                            border: Border.all(
                              color: borderColor,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 20,
                                color: AppColors.comicPurple,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SelectableText(
                                  DonateScreen.solanaAddress,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ComicPillButton(
                          label: _copied
                              ? 'Address Copied!'
                              : 'Copy Solana Address',
                          icon: _copied
                              ? Icons.check_rounded
                              : Icons.copy_rounded,
                          backgroundColor: _copied
                              ? AppColors.success
                              : AppColors.comicYellow,
                          foregroundColor: _copied
                              ? AppColors.panelSurface
                              : AppColors.inkBlack,
                          onPressed: _copyAddress,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Where donations go
                  Text(
                    'Where Your Support Goes',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const ComicPanel(
                    padding: EdgeInsets.all(14),
                    shadowOffset: Offset(4, 4),
                    child: Column(
                      children: <Widget>[
                        _ImpactRow(
                          icon: Icons.auto_awesome_rounded,
                          badgeColor: AppColors.comicPurple,
                          title: 'Advanced Generative Models',
                          subtitle:
                              'Powering higher-quality character consistency, dynamic framing, and richer comic artwork.',
                        ),
                        SizedBox(height: 14),
                        _ImpactRow(
                          icon: Icons.palette_outlined,
                          badgeColor: AppColors.comicBlue,
                          title: 'Diverse Comic Styles',
                          subtitle:
                              'Bringing manga, superhero, sci-fi, fantasy, and indie storytelling styles to life.',
                        ),
                        SizedBox(height: 14),
                        _ImpactRow(
                          icon: Icons.bolt_rounded,
                          badgeColor: AppColors.comicCoral,
                          title: 'Evolving the Studio',
                          subtitle:
                              'Funding ongoing development so StoryLua keeps growing with its community.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Thank you caption
                  ComicPanel(
                    color: AppColors.comicYellow,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shadowOffset: const Offset(3, 3),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.stars_rounded,
                          color: AppColors.inkBlack,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Thank you for supporting independent AI comic creation!',
                            style: textTheme.titleSmall?.copyWith(
                              color: AppColors.inkBlack,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonateHeaderBar extends StatelessWidget {
  const _DonateHeaderBar({required this.borderColor});

  final Color borderColor;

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
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.home);
                }
              },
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shadowOffset: const Offset(3, 3),
                child: Text(
                  'Support StoryLua',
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

class _ImpactRow extends StatelessWidget {
  const _ImpactRow({
    required this.icon,
    required this.badgeColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color badgeColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: badgeColor,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.inkBlack, width: 2),
          ),
          child: Icon(icon, size: 18, color: AppColors.panelSurface),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

