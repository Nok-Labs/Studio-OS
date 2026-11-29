import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/core/presentation/feedback/not_found_screen.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/storage/secure_storage.dart';
import 'package:studio_os/features/auth/ui/login/login_screen.dart';
import 'package:studio_os/features/auth/ui/register/register_screen.dart';
import 'package:studio_os/features/auth/ui/reset_password/forgot_password_screen.dart';
import 'package:studio_os/features/auth/ui/reset_password/reset_password_screen.dart';
import 'package:studio_os/features/auth/ui/verify/verify_screen.dart';
import 'package:studio_os/features/dashboard/ui/dashboard_screen.dart';
import 'package:studio_os/features/settings/ui/sections/profile_section.dart';
import 'package:studio_os/features/settings/ui/settings_overlay.dart';
import 'package:studio_os/features/settings/ui/settings_screen.dart'
    show SettingsScreen, closeSettings;

part 'router.g.dart';

// I guess this is pretty clear from the signature...
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// 💪 BOOM!!!! Riverpod just generated all the boilerplate
// so you dont have to. You're welcome 💅
@riverpod
GoRouter router(Ref ref) {
  return GoRouter(
    navigatorKey: navigatorKey,
    // Start inside the app. A signed-in session lands on the dashboard; a
    // signed-out one is bounced to /login by the guard below.
    initialLocation: '/dashboard',
    errorBuilder: (context, state) => NotFoundScreen(uri: state.uri),

    // Le redirect logic
    redirect: (context, state) async {
      final path = state.uri.path;

      // The token is the source of truth for "is this session signed in".
      final String? token = await ref
          .read(secureStorageProvider)
          .getAccessToken();
      final bool isLoggedIn = token != null;

      final bool isAuthRoute = [
        '/login',
        '/register',
        '/verify',
        '/forgot-password',
        '/reset-password',
      ].contains(path);

      if (!isLoggedIn) {
        // Only guard routes we know about. Anything else (a typo, an old deep
        // link) falls through so the 404 page renders instead of a confusing
        // bounce to login.
        const protectedRoutes = ['/', '/dashboard'];
        final isSettingsRoute =
            path == '/settings' || path.startsWith('/settings/');
        return protectedRoutes.contains(path) || isSettingsRoute
            ? '/login'
            : null;
      }

      // Signed in: auth screens and the bare root belong on the dashboard, so a
      // hot restart or a stale link never parks a live session on the login
      // screen.
      if (isAuthRoute || path == '/') return '/dashboard';

      return null;
    },

    routes: [
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),

      GoRoute(
        path: '/verify',
        name: 'verify',
        builder: (context, state) {
          final email =
              (state.extra as String?) ??
              state.uri.queryParameters['email'] ??
              '';
          return VerifyScreen(email: email);
        },
      ),

      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) {
          final email =
              (state.extra as String?) ??
              state.uri.queryParameters['email'] ??
              '';
          return ResetPasswordScreen(email: email);
        },
      ),

      GoRoute(
        path: '/404',
        name: 'not-found',
        builder: (context, state) => NotFoundScreen(uri: state.uri),
      ),

      // The shell owns the dashboard. Settings is a child presentation: a
      // right pane on wide screens, a full-screen route on compact ones.
      ShellRoute(
        builder: (context, state, child) {
          final path = state.uri.path;
          final isSettings =
              path == '/settings' || path.startsWith('/settings/');
          final compact =
              windowSizeFor(MediaQuery.sizeOf(context).width) ==
              WindowSize.compact;

          if (isSettings && compact) return child;

          return Stack(
            fit: StackFit.expand,
            children: [
              ExcludeFocus(
                excluding: isSettings,
                child: const DashboardScreen(key: ValueKey('dashboard-shell')),
              ),
              if (isSettings)
                SettingsOverlay(
                  child: child,
                  onClose: () => closeSettings(context),
                )
              else
                const SizedBox.shrink(),
            ],
          );
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            name: 'dashboard',
            builder: (context, state) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => _settingsScreen(context),
            routes: [
              GoRoute(
                path: 'profile',
                name: 'settingsProfile',
                builder: (context, state) => _settingsScreen(context),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

SettingsScreen _settingsScreen(BuildContext context) {
  final compact =
      windowSizeFor(MediaQuery.sizeOf(context).width) == WindowSize.compact;

  return SettingsScreen(
    compact: compact,
    sectionContent: const ProfileSection(),
  );
}
