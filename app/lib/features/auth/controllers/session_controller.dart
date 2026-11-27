import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/auth/data/repository/auth_repository.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

part 'session_controller.g.dart';

/// Owns the end of a session.
///
/// Sits at feature level, not under a screen: logging out is an app-wide
/// operation, and any screen that offers it (dashboard, account, shell) goes
/// through the same path.
@Riverpod(keepAlive: true, name: 'sessionProvider')
class SessionController extends _$SessionController {
  @override
  void build() {}

  /// Revokes the refresh token and clears the local session, then drops every
  /// provider holding the previous user's data so the next sign-in starts
  /// from the server rather than from memory.
  ///
  /// Errors are swallowed by design: logout must always succeed locally.
  Future<void> logOut() async {
    await ref.read(authRepositoryProvider).logout();
    ref
      ..invalidate(profileProvider)
      ..invalidate(projectsProvider);
  }
}
