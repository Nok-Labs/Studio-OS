import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

part 'create_project_controller.g.dart';

@riverpod
class CreateProjectController extends _$CreateProjectController {
  @override
  FutureOr<void> build() => null;

  Future<void> submit({required String name, String? summary}) async {
    if (state.isLoading) return;
    state = const AsyncValue.loading();

    try {
      final trimmedSummary = summary?.trim();
      await ref
          .read(projectsProvider.notifier)
          .createProject(
            name: name.trim(),
            summary: trimmedSummary == null || trimmedSummary.isEmpty
                ? null
                : trimmedSummary,
          );
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
