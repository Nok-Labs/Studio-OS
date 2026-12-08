import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/data/repository/project_repository.dart';

part 'projects_controller.g.dart';

/// The signed-in user's project list. AutoDispose on purpose: it is
/// screen-scoped, so it refetches on mount and is refreshed with
/// `ref.invalidate(projectsProvider)`.
@Riverpod(name: 'projectsProvider')
class ProjectsController extends _$ProjectsController {
  @override
  Future<List<ProjectData>> build() async {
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

  Future<void> archiveProject(String id) async {
    final result = await ref.read(projectRepositoryProvider).archiveProject(id);
    result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (_) {
        final current = state.value ?? const <ProjectData>[];
        state = AsyncValue.data(current.where((p) => p.id != id).toList());
      },
    );
    ref.invalidate(archivedProjectsProvider);
  }

  Future<void> restoreProject(String id) async {
    final result = await ref.read(projectRepositoryProvider).restoreProject(id);
    result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (project) {
        final current = state.value ?? const <ProjectData>[];
        state = AsyncValue.data(_sorted([project, ...current]));
      },
    );
    ref.invalidate(archivedProjectsProvider);
  }

  Future<void> deleteProject(String id) async {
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
    sorted.sort(
      (a, b) => (b.lastActivityAt ?? b.updatedAt).compareTo(
        a.lastActivityAt ?? a.updatedAt,
      ),
    );
    return sorted;
  }

  /// Finds one project in the loaded list. Null while loading or when absent.
  /// Single-project screens read from [projectsProvider] instead of keeping a
  /// second controller in sync.
  static ProjectData? fromList(List<ProjectData>? projects, String id) {
    if (projects == null) return null;
    for (final project in projects) {
      if (project.id == id) return project;
    }
    return null;
  }
}

/// Owner-only archived projects, newest archive first.
@Riverpod(name: 'archivedProjectsProvider')
class ArchivedProjectsController extends _$ArchivedProjectsController {
  @override
  Future<List<ProjectData>> build() async {
    final result = await ref
        .read(projectRepositoryProvider)
        .listArchivedProjects();
    return result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (projects) => projects,
    );
  }
}
