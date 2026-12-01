import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';

part 'set_display_name_controller.g.dart';

@riverpod
class SetDisplayNameController extends _$SetDisplayNameController {
  @override
  FutureOr<void> build() => null;

  Future<void> save({
    required String firstName,
    required String lastName,
  }) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();

    final trimmedFirst = firstName.trim();
    final trimmedLast = lastName.trim();
    final displayName = [
      trimmedFirst,
      trimmedLast,
    ].where((s) => s.isNotEmpty).join(' ');

    final failure = await ref
        .read(profileProvider.notifier)
        .updateProfile(
          ProfileUpdateRequest(
            firstName: trimmedFirst.isNotEmpty ? trimmedFirst : null,
            lastName: trimmedLast.isNotEmpty ? trimmedLast : null,
            displayName: displayName.isNotEmpty ? displayName : null,
          ),
        );

    state = failure != null
        ? AsyncValue.error(failure, StackTrace.current)
        : const AsyncValue.data(null);
  }
}
