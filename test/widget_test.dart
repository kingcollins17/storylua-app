import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:storylua/app_router.dart';
import 'package:storylua/core/local_storage_service.dart';
import 'package:storylua/main.dart';
import 'package:storylua/presentation/controllers/auth_controller.dart';
import 'package:storylua/presentation/screens/comic_studio_screen.dart';
import 'package:storylua/presentation/screens/login_screen.dart';
import 'package:storylua/presentation/screens/register_screen.dart';
import 'package:storylua/presentation/screens/settings_screen.dart';

class _InMemoryStorageService extends LocalStorageService {
  final Map<String, dynamic> _data = <String, dynamic>{};

  @override
  Future<void> add(String key, dynamic value) async => _data[key] = value;

  @override
  Future<dynamic> get(String key, {dynamic defaultValue}) async =>
      _data.containsKey(key) ? _data[key] : defaultValue;

  @override
  Future<bool> containsKey(String key) async => _data.containsKey(key);

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<int> clear() async {
    final int count = _data.length;
    _data.clear();
    return count;
  }

  @override
  Future<Map<dynamic, dynamic>> getAll() async =>
      Map<dynamic, dynamic>.from(_data);
}

void main() {
  testWidgets('HomeScreen renders neo-brutalist comic layout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: StoryluaApp()));
    await tester.pumpAndSettle();

    expect(find.text('StoryLua Comics'), findsOneWidget);
    expect(find.text('Create New Comic'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Fantasy'), findsNWidgets(2));
    expect(find.text('Science-Fiction'), findsOneWidget);
    expect(find.text('Superhero'), findsNWidgets(2));
  });

  testWidgets('LoginScreen renders comic auth fields and actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(
            _InMemoryStorageService(),
          ),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('StoryLua Comics'), findsOneWidget);
    expect(find.text('Your email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('RegisterScreen renders comic auth fields and actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(
            _InMemoryStorageService(),
          ),
        ],
        child: const MaterialApp(home: RegisterScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('StoryLua Comics'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('@'), findsOneWidget);
    expect(find.text('Your email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('ComicStudioScreen updates comic structure from user messages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ComicStudioScreen(storyId: '')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Comic Studio'), findsOneWidget);
    expect(
      find.text('Untitled Issue #1  •  1 chars  •  1 panels'),
      findsOneWidget,
    );

    await tester.tap(find.text('Add a villain'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(
      find.text('Untitled Issue #1  •  2 chars  •  1 panels'),
      findsOneWidget,
    );
  });

  testWidgets('HomeScreen navigates to SettingsScreen on settings tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(
            _InMemoryStorageService(),
          ),
        ],
        child: const StoryluaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Studio Preferences'), findsOneWidget);
    expect(find.text('Sound Effects'), findsOneWidget);
  });

  testWidgets('Navigating to studio without accessToken redirects to LoginScreen', (
    WidgetTester tester,
  ) async {
    final _InMemoryStorageService storage = _InMemoryStorageService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
          appRouterProvider.overrideWithValue(AppRouter.createRouter(storage)),
        ],
        child: const StoryluaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create New Comic'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Navigating to studio with accessToken opens ComicStudioScreen', (
    WidgetTester tester,
  ) async {
    final _InMemoryStorageService storage = _InMemoryStorageService();
    await storage.add(AuthController.accessTokenKey, 'valid_jwt');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(storage),
          appRouterProvider.overrideWithValue(AppRouter.createRouter(storage)),
        ],
        child: const StoryluaApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create New Comic'));
    await tester.pumpAndSettle();

    expect(find.byType(ComicStudioScreen), findsOneWidget);
  });

  testWidgets('RegisterScreen validates empty fields and shows error toast', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(
            _InMemoryStorageService(),
          ),
        ],
        child: const MaterialApp(home: RegisterScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Please fill in all required fields'), findsOneWidget);
    expect(find.text('Please enter a username'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please create a password'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
