import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:storylua/core/extensions/object_extensions.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/local_storage_service.dart';
import '../../core/models/models.dart';
import '../controllers/auth_controller.dart';
import '../controllers/settings_controller.dart';

/// Simple neo-brutalist comic settings screen for StoryLua.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final settingsState =
        ref.watch(settingsControllerProvider).value ?? const SettingsState();
    final settingsNotifier = ref.read(settingsControllerProvider.notifier);
    final User? user = authState.value?..toJson().debugLog();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.chalkWhite : AppColors.inkBlack;

    return Scaffold(
      body: Column(
        children: <Widget>[
          Container(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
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
                        'Settings',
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
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Account',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  ComicPanel(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.comicYellow,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.inkBlack,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: AppColors.inkBlack,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                user?.fullName ?? 'Guest Creator',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                user?.email ?? 'Sign in to sync your comics',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        ComicPillButton(
                          label: user == null ? 'Log in' : 'Refresh',
                          backgroundColor: AppColors.comicBlue,
                          foregroundColor: AppColors.panelSurface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          fontSize: 12,
                          onPressed: () {
                            if (user == null) {
                              context.push(AppRoutes.login);
                            } else {
                              ref.read(authControllerProvider.notifier).refresh(
                                    onSuccess: () => context.showSuccessMessage(
                                      'Profile refreshed!',
                                    ),
                                    onError: (Object err) =>
                                        context.showErrorMessage(
                                      err.toString(),
                                    ),
                                  );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Studio Preferences',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  _SettingsToggleTile(
                    icon: Icons.volume_up_outlined,
                    iconColor: AppColors.comicCoral,
                    title: 'Sound Effects',
                    value: settingsState.soundEffects,
                    onChanged: settingsNotifier.setSoundEffects,
                  ),
                  const SizedBox(height: 10),
                  _SettingsToggleTile(
                    icon: Icons.vibration_rounded,
                    iconColor: AppColors.comicPurple,
                    title: 'Haptic Feedback',
                    value: settingsState.haptics,
                    onChanged: settingsNotifier.setHaptics,
                  ),
                  const SizedBox(height: 10),
                  _SettingsToggleTile(
                    icon: Icons.save_outlined,
                    iconColor: AppColors.comicTeal,
                    title: 'Auto-Save Drafts',
                    value: settingsState.autoSaveDrafts,
                    onChanged: settingsNotifier.setAutoSaveDrafts,
                  ),
                  const SizedBox(height: 24),
                  ComicPillButton(
                    label: 'Clear Local Cache',
                    icon: Icons.delete_outline_rounded,
                    backgroundColor: AppColors.comicYellow,
                    foregroundColor: AppColors.inkBlack,
                    onPressed: () async {
                      await appStorage.clear();
                      ref.invalidate(settingsControllerProvider);
                      if (!context.mounted) return;
                      context.showSuccessMessage('Local cache cleared!');
                    },
                  ),
                  if (user != null) ...<Widget>[
                    const SizedBox(height: 12),
                    ComicPillButton(
                      label: 'Log out',
                      icon: Icons.logout_rounded,
                      backgroundColor: AppColors.comicRed,
                      foregroundColor: AppColors.panelSurface,
                      onPressed: () {
                        ref.read(authControllerProvider.notifier).logout(
                              onSuccess: () {
                                if (!context.mounted) return;
                                context.showSuccessMessage('Logged out!');
                                context.go(AppRoutes.login);
                              },
                              onError: (Object err) {
                                if (!context.mounted) return;
                                context.showErrorMessage(
                                  err.toString(),
                                  title: 'Logout Failed',
                                );
                              },
                            );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsToggleTile extends StatelessWidget {
  const _SettingsToggleTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ComicPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      shadowOffset: const Offset(3, 3),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor,
              border: Border.all(color: AppColors.inkBlack, width: 2),
            ),
            child: Icon(icon, size: 18, color: AppColors.panelSurface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Switch(
            value: value,
            activeColor: AppColors.comicYellow,
            activeTrackColor: AppColors.comicTeal,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
