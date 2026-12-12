import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/design/design.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/error_extensions.dart';
import '../controllers/auth_controller.dart';
import '../controllers/saved_credentials_controller.dart';
import 'auth/auth_widgets.dart';

/// Login screen following StoryLua's neo-brutalist comic design pattern
/// and wired to [AuthController.login].
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _savedAccountSheetShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _maybeShowSavedAccountSheet(),
    );
  }

  Future<void> _maybeShowSavedAccountSheet() async {
    if (!mounted || _savedAccountSheetShown) return;
    final authState = ref.read(authControllerProvider);
    if (authState.isLoading || authState.value != null) return;

    final SavedCredentials? creds =
        await ref.read(savedCredentialsControllerProvider.future);
    if (!mounted || _savedAccountSheetShown || creds == null) return;

    final latestAuth = ref.read(authControllerProvider);
    if (latestAuth.isLoading || latestAuth.value != null) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;

    _savedAccountSheetShown = true;
    await _showSavedAccountSheet(creds);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _showSavedAccountSheet(SavedCredentials creds) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final bool isDark = Theme.of(sheetContext).brightness == Brightness.dark;
        final Color altSurface =
            isDark ? AppColors.noirSurfaceAlt : AppColors.panelSurfaceAlt;
        final TextTheme textTheme = Theme.of(sheetContext).textTheme;

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: ComicPanel(
              padding: const EdgeInsets.all(18),
              shadowOffset: const Offset(5, 5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const ComicRibbonTag(
                        label: 'SAVED ACCOUNT',
                        backgroundColor: AppColors.comicTeal,
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Quick Sign In',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sign right back in with your saved credentials without retyping your email and password.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  ComicPanel(
                    color: altSurface,
                    padding: const EdgeInsets.all(12),
                    shadowOffset: const Offset(3, 3),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.comicYellow,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.inkBlack,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppColors.inkBlack,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                creds.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '••••••••  •  Saved locally',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Forget saved account',
                          onPressed: () async {
                            await ref
                                .read(savedCredentialsControllerProvider.notifier)
                                .clearCredentials();
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.comicRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ComicPillButton(
                    label: 'Sign In Now',
                    icon: Icons.bolt_rounded,
                    backgroundColor: AppColors.comicYellow,
                    foregroundColor: AppColors.inkBlack,
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _emailController.text = creds.email;
                      _passwordController.text = creds.password;
                      _submit();
                    },
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(
                      'Use another account',
                      style: textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      context.showComicToast(
        message: 'Please fill in all required fields',
        type: ComicMessageType.error,
      );
      return;
    }

    await ref.read(authControllerProvider.notifier).login(
          username: _emailController.text.trim(),
          password: _passwordController.text,
          onSuccess: () {
            if (!mounted) return;
            context.showSuccessMessage('Welcome back to StoryLua!');
            context.go(AppRoutes.home);
          },
          onError: (Object error) {
            if (!mounted) return;
            context.showErrorMessage(
              error.toReadableError(),
              title: 'Login Failed',
            );
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoading = ref.watch(authControllerProvider).isLoading;

    return ComicAuthScaffold(
      subtitle: 'Sign in to continue your comic',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ComicLabeledTextField(
              label: 'Your email',
              hintText: 'Enter your email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email or user ID';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ComicLabeledTextField(
              label: 'Password',
              hintText: 'Enter your password',
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ComicAuthSubmitButton(
              label: 'Log in',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 14),
            ComicAuthSwitchButton(
              prefixText: "Don't have an account?",
              actionText: 'Register!',
              onPressed: () => context.go(AppRoutes.register),
            ),
          ],
        ),
      ),
    );
  }
}
