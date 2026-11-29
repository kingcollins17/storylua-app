import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app_router.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/extensions/error_extensions.dart';
import '../controllers/auth_controller.dart';
import 'auth/auth_widgets.dart';

/// Registration screen following StoryLua's neo-brutalist comic design pattern
/// and wired to [AuthController.register].
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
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

    final String rawUsername = _fullNameController.text.trim();
    final String formattedUsername = rawUsername.startsWith('@')
        ? rawUsername
        : '@$rawUsername';
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    await ref.read(authControllerProvider.notifier).register(
          fullName: formattedUsername,
          email: email,
          password: password,
          onSuccess: (_) {
            if (!mounted) return;
            context.showSuccessMessage('Account created!');
            context.go(AppRoutes.home);
          },
          onError: (Object error) {
            if (!mounted) return;
            context.showErrorMessage(
              error.toReadableError(),
              title: 'Registration Failed',
            );
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoading = ref.watch(authControllerProvider).isLoading;

    return ComicAuthScaffold(
      subtitle: 'Create an account to start drawing',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ComicLabeledTextField(
              label: 'Username',
              hintText: 'Enter your username',
              prefixText: '@',
              controller: _fullNameController,
              textInputAction: TextInputAction.next,
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a username';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ComicLabeledTextField(
              label: 'Your email',
              hintText: 'Enter your email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ComicLabeledTextField(
              label: 'Password',
              hintText: 'Create a password',
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return 'Please create a password';
                }
                return null;
              },
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            const SizedBox(height: 24),
            ComicAuthSubmitButton(
              label: 'Register',
              isLoading: isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 14),
            ComicAuthSwitchButton(
              prefixText: 'Already have an account?',
              actionText: 'Log in!',
              onPressed: () => context.go(AppRoutes.login),
            ),
          ],
        ),
      ),
    );
  }
}
