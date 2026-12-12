import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/local_storage_service.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/screens/comic_studio_screen.dart';
import 'presentation/screens/create_story_screen.dart';
import 'presentation/screens/donate_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/register_screen.dart';
import 'presentation/screens/settings_screen.dart';

/// Route path and name declarations used across the application.
abstract final class AppRoutes {
  static const String home = '/';
  static const String homeName = 'home';

  static const String login = '/login';
  static const String loginName = 'login';

  static const String register = '/register';
  static const String registerName = 'register';

  static const String createStory = '/create-story';
  static const String createStoryName = 'createStory';

  static const String studio = '/studio/:storyId';
  static const String studioName = 'studio';

  static const String settings = '/settings';
  static const String settingsName = 'settings';

  static const String donate = '/donate';
  static const String donateName = 'donate';
}

/// Central application router configuration using [GoRouter].
class AppRouter {
  AppRouter._();

  /// Root navigator key for top-level navigation.
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Application [GoRouter] definition.
  static final GoRouter router = createRouter(LocalStorageService());

  /// Creates a [GoRouter] wired with [storage] for auth redirect checks.
  static GoRouter createRouter(LocalStorageService storage) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.home,
      debugLogDiagnostics: true,
      redirect: (BuildContext context, GoRouterState state) async {
        final needsAuth = state.matchedLocation.startsWith('/studio') ||
            state.matchedLocation == AppRoutes.createStory;
        if (needsAuth) {
          final dynamic token =
              await storage.get(AuthController.accessTokenKey);
          if (token is! String || token.isEmpty) {
            return AppRoutes.login;
          }
        }
        return null;
      },
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.home,
          name: AppRoutes.homeName,
          builder: (BuildContext context, GoRouterState state) =>
              const HomeScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          name: AppRoutes.loginName,
          builder: (BuildContext context, GoRouterState state) =>
              const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.register,
          name: AppRoutes.registerName,
          builder: (BuildContext context, GoRouterState state) =>
              const RegisterScreen(),
        ),
        GoRoute(
          path: AppRoutes.createStory,
          name: AppRoutes.createStoryName,
          builder: (BuildContext context, GoRouterState state) =>
              const CreateStoryScreen(),
        ),
        GoRoute(
          path: AppRoutes.studio,
          name: AppRoutes.studioName,
          builder: (BuildContext context, GoRouterState state) {
            final storyId = state.pathParameters['storyId'] ?? '';
            final initialQuery = state.uri.queryParameters['initialQuery'];
            return ComicStudioScreen(
              storyId: storyId,
              initialQuery: initialQuery,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: AppRoutes.settingsName,
          builder: (BuildContext context, GoRouterState state) =>
              const SettingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.donate,
          name: AppRoutes.donateName,
          builder: (BuildContext context, GoRouterState state) =>
              const DonateScreen(),
        ),
      ],
      errorBuilder: (BuildContext context, GoRouterState state) =>
          _RouterErrorScreen(error: state.error),
    );
  }
}

/// Riverpod provider exposing the application [GoRouter] instance.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>(
  (Ref ref) => AppRouter.createRouter(appStorage),
);

class _RouterErrorScreen extends StatelessWidget {
  const _RouterErrorScreen({this.error});

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                error?.toString() ?? 'The requested route could not be found.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

