import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/projects/data/models/task.dart';
import 'package:studio_os/features/projects/data/repository/project_repository.dart';

part 'project_tasks_controller.g.dart';

/// Tasks for one project. AutoDispose on purpose: it is screen-scoped, so it
/// refetches when the tab mounts and is refreshed with
/// `ref.invalidate(projectTasksProvider(projectId))`.
@Riverpod(name: 'projectTasksProvider')
class ProjectTasksController extends _$ProjectTasksController {
  @override
  Future<List<TaskData>> build(String projectId) async {
    final result = await ref
        .read(projectRepositoryProvider)
        .listProjectTasks(projectId);

    return result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (tasks) => tasks,
    );
  }
}
