import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/core/errors/error_mapper.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/auth/data/repository/auth_repository.dart';

part 'profile_controller.g.dart';

@Riverpod(keepAlive: true, name: "profileProvider")
class ProfileController extends _$ProfileController {
  @override
  FutureOr<ProfileData> build() async {
    final result = await ref.read(authRepositoryProvider).getMe();
    return result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (profile) => profile,
    );
  }

  /// Saves changed fields and returns the failure, if any.
  ///
  /// Neither the loading nor the error state touches this provider: the profile
  /// screen keeps rendering the form (and what the user typed) while the request
  /// is in flight, and a failure comes back to be shown as a toast. Only a new
  /// profile lands in state, so the rest of the app sees the update immediately.
  Future<Failure?> updateProfile(ProfileUpdateRequest request) async {
    final result = await ref.read(authRepositoryProvider).updateMe(request);

    return result.fold(
      ifLeft: (failure) => failure,
      ifRight: (profile) {
        state = AsyncValue.data(profile);
        return null;
      },
    );
  }

  /// Permanently deletes the account and invalidates profile state.
  Future<Failure?> deleteAccount() async {
    final result = await ref.read(authRepositoryProvider).deleteMe();
    return result.fold(
      ifLeft: (failure) => failure,
      ifRight: (_) {
        ref.invalidateSelf();
        return null;
      },
    );
  }
}
