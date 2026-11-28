import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/data/sample_projects.dart';
import 'package:studio_os/features/projects/data/repository/project_repository.dart';

part 'projects_controller.g.dart';

/// The signed-in user's project list. AutoDispose on purpose: it is
/// screen-scoped, so it refetches on mount and is refreshed with
/// `ref.invalidate(projectsProvider)`.
@Riverpod(name: 'projectsProvider')
class ProjectsController extends _$ProjectsController {
  @override
  Future<List<ProjectData>> build() async {
    // Design fixtures, debug only. See `sample_projects.dart`.
    if (kDebugMode && previewProjects) return _sorted(sampleProjects());

    final result = await ref.read(projectRepositoryProvider).listProjects();

    return result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (projects) => _sorted(projects),
    );
  }

  Future<void> createProject({required String name, String? summary}) async {
    if (state.isLoading) return;

    final trimmedName = name.trim();
    final trimmedSummary = summary?.trim();
    final request = CreateProjectRequest(
      name: trimmedName,
      summary: trimmedSummary == null || trimmedSummary.isEmpty
          ? null
          : trimmedSummary,
    );

    // Debug fixtures never hit the network; keep the flow working locally.
    if (kDebugMode && previewProjects) {
      final now = DateTime.now();
      final project = ProjectData(
        id: 'local_${now.microsecondsSinceEpoch}',
        ownerId: 'preview',
        name: request.name,
        summary: request.summary,
        status: 'active',
        createdAt: now,
        updatedAt: now,
      );
      final current = state.value ?? const <ProjectData>[];
      state = AsyncValue.data(_sorted([project, ...current]));
      return;
    }

    final result = await ref
        .read(projectRepositoryProvider)
        .createProject(request);

    result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (project) {
        final current = state.value ?? const <ProjectData>[];
        state = AsyncValue.data(_sorted([project, ...current]));
      },
    );
  }

  Future<void> deleteProject(String id) async {
    if (kDebugMode && previewProjects) {
      final current = state.value ?? const <ProjectData>[];
      state = AsyncValue.data(current.where((p) => p.id != id).toList());
      return;
    }

    final result = await ref.read(projectRepositoryProvider).deleteProject(id);

    result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (_) {
        final current = state.value ?? const <ProjectData>[];
        state = AsyncValue.data(current.where((p) => p.id != id).toList());
      },
    );
  }

  List<ProjectData> _sorted(List<ProjectData> projects) {
    final sorted = [...projects];
    sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted;
  }
}

/// One project for the detail screen, cached per id. Watching
/// `projectProvider(id)` gives the screen loading and error states for free —
/// a single-project fetch gets its own controller, never a method hanging off
/// the list controller.
@Riverpod(name: 'projectProvider')
class ProjectController extends _$ProjectController {
  @override
  Future<ProjectData> build(String projectId) async {
    final result = await ref
        .read(projectRepositoryProvider)
        .getProject(projectId);

    return result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (project) => project,
    );
  }
}
