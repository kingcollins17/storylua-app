import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_storage_service.dart';

/// Locally saved email and password for quick sign-in after logout.
class SavedCredentials {
  const SavedCredentials({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}

/// Riverpod [AsyncNotifier] managing saved login credentials via [appStorage].
class SavedCredentialsController extends AsyncNotifier<SavedCredentials?> {
  static const String emailKey = 'saved_login_email';
  static const String passwordKey = 'saved_login_password';

  @override
  Future<SavedCredentials?> build() async {
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      appStorage.get(emailKey),
      appStorage.get(passwordKey),
    ]);

    final dynamic email = results[0];
    final dynamic password = results[1];
    if (email is String && email.trim().isNotEmpty && password is String) {
      return SavedCredentials(email: email.trim(), password: password);
    }
    return null;
  }

  /// Persists [email] and [password] to [appStorage] for quick sign-in.
  Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) return;

    await Future.wait<void>(<Future<void>>[
      appStorage.add(emailKey, trimmedEmail),
      appStorage.add(passwordKey, password),
    ]);

    state = AsyncData<SavedCredentials?>(
      SavedCredentials(email: trimmedEmail, password: password),
    );
  }

  /// Removes any saved login credentials from [appStorage].
  Future<void> clearCredentials() async {
    await Future.wait<void>(<Future<void>>[
      appStorage.delete(emailKey),
      appStorage.delete(passwordKey),
    ]);

    state = const AsyncData<SavedCredentials?>(null);
  }
}

/// Riverpod provider exposing [SavedCredentialsController].
final savedCredentialsControllerProvider =
    AsyncNotifierProvider<SavedCredentialsController, SavedCredentials?>(
  SavedCredentialsController.new,
);

