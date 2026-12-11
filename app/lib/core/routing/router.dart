import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/core/presentation/feedback/not_found_screen.dart';
import 'package:studio_os/core/presentation/shell/shell_placeholder_screen.dart';
import 'package:studio_os/core/storage/secure_storage.dart';
import 'package:studio_os/features/auth/ui/login/login_screen.dart';
import 'package:studio_os/features/auth/ui/register/register_screen.dart';
import 'package:studio_os/features/auth/ui/reset_password/forgot_password_screen.dart';
import 'package:studio_os/features/auth/ui/reset_password/reset_password_screen.dart';
import 'package:studio_os/features/auth/ui/verify/verify_screen.dart';
import 'package:studio_os/features/home/ui/home_screen.dart';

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
    errorBuilder: (context, _) => const NotFoundScreen(),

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
        final isProjectsRoute =
            path == '/projects' || path.startsWith('/projects/');
        final isTasksRoute = path == '/tasks' || path.startsWith('/tasks/');
        final isHelpRoute = path == '/help' || path.startsWith('/help/');
        return protectedRoutes.contains(path) ||
                isSettingsRoute ||
                isProjectsRoute ||
                isTasksRoute ||
                isHelpRoute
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
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const HomeScreen(),
      ),

      GoRoute(
        path: '/tasks',
        name: 'tasks',
        builder: (context, state) =>
            const ShellPlaceholderScreen(title: 'My tasks'),
      ),

      GoRoute(
        path: '/tasks/overdue',
        name: 'tasks-overdue',
        builder: (context, state) =>
            const ShellPlaceholderScreen(title: 'Overdue'),
      ),

      GoRoute(
        path: '/projects',
        name: 'projects',
        builder: (context, state) =>
            const ShellPlaceholderScreen(title: 'All projects'),
      ),

      GoRoute(
        path: '/projects/archived',
        name: 'projects-archived',
        builder: (context, state) =>
            const ShellPlaceholderScreen(title: 'Archived projects'),
      ),

      GoRoute(
        path: '/projects/:projectId',
        name: 'project-overview',
        builder: (context, _) =>
            const ShellPlaceholderScreen(title: 'Project overview'),
      ),

      GoRoute(
        path: '/projects/:projectId/tasks',
        name: 'project-tasks',
        builder: (context, _) =>
            const ShellPlaceholderScreen(title: 'Project tasks'),
      ),

      GoRoute(
        path: '/projects/:projectId/tasks/assigned',
        name: 'project-tasks-assigned',
        builder: (context, _) =>
            const ShellPlaceholderScreen(title: 'Assigned to me'),
      ),

      GoRoute(
        path: '/projects/:projectId/team',
        name: 'project-team',
        builder: (context, _) =>
            const ShellPlaceholderScreen(title: 'Project team'),
      ),

      GoRoute(
        path: '/projects/:projectId/settings',
        name: 'project-settings',
        builder: (context, _) =>
            const ShellPlaceholderScreen(title: 'Project settings'),
      ),

      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) =>
            const ShellPlaceholderScreen(title: 'Settings'),
      ),

      GoRoute(
        path: '/help',
        name: 'help',
        builder: (context, state) =>
            const ShellPlaceholderScreen(title: 'Help'),
      ),

      GoRoute(
        path: '/404',
        name: 'not-found',
        builder: (context, _) => const NotFoundScreen(),
      ),
    ],
  );
}
