import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/core/presentation/feedback/not_found_screen.dart';
import 'package:studio_os/core/storage/secure_storage.dart';
import 'package:studio_os/features/auth/ui/login/login_screen.dart';
import 'package:studio_os/features/auth/ui/register/register_screen.dart';
import 'package:studio_os/features/auth/ui/reset_password/forgot_password_screen.dart';
import 'package:studio_os/features/auth/ui/reset_password/reset_password_screen.dart';
import 'package:studio_os/features/auth/ui/verify/verify_screen.dart';
import 'package:studio_os/features/dashboard/ui/dashboard_screen.dart';
import 'package:studio_os/features/dashboard/ui/my_tasks_screen.dart';
import 'package:studio_os/features/projects/ui/archived_projects_screen.dart';
import 'package:studio_os/features/projects/ui/project_shell.dart';
import 'package:studio_os/features/projects/ui/tabs/overview_tab.dart';
import 'package:studio_os/features/projects/ui/tabs/settings_tab.dart';
import 'package:studio_os/features/projects/ui/tabs/tasks_tab.dart';
import 'package:studio_os/features/projects/ui/tabs/team_tab.dart';
import 'package:studio_os/features/settings/ui/settings_screen.dart'
    show SettingsScreen;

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
        final isProjectsRoute =
            path == '/projects' || path.startsWith('/projects/');
        return protectedRoutes.contains(path) ||
                isSettingsRoute ||
                isProjectsRoute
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

      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const MyTasksScreen(),
      ),

      GoRoute(
        path: '/projects',
        name: 'projects',
        builder: (context, state) => const DashboardScreen(),
      ),

      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),

      GoRoute(
        path: '/projects/archived',
        name: 'archivedProjects',
        builder: (context, state) => const ArchivedProjectsScreen(),
      ),

      // The shell hangs off the parameterized project route. go_router does
      // not allow path parameters on a StatefulShellBranch's default route,
      // so the tabs are parameter-free children and the bare project URL
      // redirects to the overview tab.
      GoRoute(
        path: '/projects/:projectId',
        redirect: (context, state) => state.uri.pathSegments.length == 2
            ? '/projects/${state.pathParameters['projectId']}/overview'
            : null,
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) => ProjectShell(
              projectId: state.pathParameters['projectId'] ?? '',
              navigationShell: navigationShell,
            ),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'overview',
                    name: 'project',
                    builder: (context, state) => ProjectOverviewTab(
                      projectId: state.pathParameters['projectId']!,
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'tasks',
                    name: 'projectTasks',
                    builder: (context, state) => ProjectTasksTab(
                      projectId: state.pathParameters['projectId']!,
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'team',
                    name: 'projectTeam',
                    builder: (context, state) => ProjectTeamTab(
                      projectId: state.pathParameters['projectId']!,
                    ),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: 'settings',
                    name: 'projectSettings',
                    builder: (context, state) => ProjectSettingsTab(
                      projectId: state.pathParameters['projectId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
