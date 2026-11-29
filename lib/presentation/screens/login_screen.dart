import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/error_extensions.dart';
import '../controllers/auth_controller.dart';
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

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    context.showInfoMessage('Password reset link coming soon!'),
                child: Text(
                  'Forgot password?',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 8),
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
