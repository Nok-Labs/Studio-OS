import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/data/models/task.dart';
import 'package:studio_os/features/projects/data/repository/project_repository.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

part 'my_tasks_controller.g.dart';

enum TaskViewMode { board, list }

enum MyTaskStatus { all, todo, inProgress, done }

enum DueGroup { overdue, today, thisWeek, later, noDate }

typedef MyTasksView = ({
  List<TaskData> tasks,
  Map<DueGroup, List<TaskData>> groups,
  Map<String, String> projectNames,
  bool hasAny,
});

/// Tasks assigned to the signed-in user across live projects.
@Riverpod(name: 'myTasksProvider')
class MyTasksController extends _$MyTasksController {
  @override
  Future<List<TaskData>> build() async {
    final result = await ref.read(projectRepositoryProvider).listMyTasks();
    return result.fold(
      ifLeft: (failure) => throw failure,
      ifRight: (tasks) => tasks,
    );
  }

  Future<void> createTask({
    required String projectId,
    required String title,
  }) async {
    final result = await ref
        .read(projectRepositoryProvider)
        .createTask(
          projectId,
          CreateTaskRequest(
            title: title,
            area: 'backend',
            tags: const [],
            status: 'todo',
            assigneeId: ref.read(profileProvider).value?.id,
          ),
        );
    result.fold(ifLeft: (failure) => throw failure, ifRight: (_) => null);
    ref.invalidate(myTasksProvider);
  }
}

@riverpod
class MyTaskQuery extends _$MyTaskQuery {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

@riverpod
class MyTaskStatusFilter extends _$MyTaskStatusFilter {
  @override
  MyTaskStatus build() => MyTaskStatus.all;

  void set(MyTaskStatus value) => state = value;
}

@riverpod
class MyTaskProjectFilter extends _$MyTaskProjectFilter {
  @override
  String? build() => null;

  void set(String? projectId) => state = projectId;
}

@riverpod
class MyTaskViewMode extends _$MyTaskViewMode {
  @override
  TaskViewMode build() => TaskViewMode.list;

  void set(TaskViewMode value) => state = value;
}

/// Filters and groups my tasks. All presentation decisions live here so the
/// screen only renders the result.
@riverpod
AsyncValue<MyTasksView> myTasksView(Ref ref) {
  final tasksAsync = ref.watch(myTasksProvider);
  final query = ref.watch(myTaskQueryProvider).trim().toLowerCase();
  final status = ref.watch(myTaskStatusFilterProvider);
  final projectId = ref.watch(myTaskProjectFilterProvider);
  final projects = ref.watch(projectsProvider).value ?? const <ProjectData>[];

  final projectNames = <String, String>{
    for (final project in projects) project.id: project.name,
  };

  return tasksAsync.whenData((tasks) {
    final filtered = tasks.where((task) {
      final matchesQuery =
          query.isEmpty || task.title.toLowerCase().contains(query);
      final matchesProject = projectId == null || task.projectId == projectId;
      final matchesStatus = switch (status) {
        MyTaskStatus.all => true,
        MyTaskStatus.todo => task.status == 'todo',
        MyTaskStatus.inProgress => task.status == 'in_progress',
        MyTaskStatus.done => task.status == 'done',
      };
      return matchesQuery && matchesProject && matchesStatus;
    }).toList();

    final now = DateTime.now();
    final groups = <DueGroup, List<TaskData>>{
      for (final group in DueGroup.values) group: <TaskData>[],
    };
    for (final task in filtered) {
      groups[dueGroupForTask(task, now)]!.add(task);
    }
    for (final group in groups.values) {
      group.sort((a, b) {
        final aDue = a.dueDate ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDue = b.dueDate ?? DateTime.fromMillisecondsSinceEpoch(0);
        final byDue = aDue.compareTo(bDue);
        return byDue != 0 ? byDue : b.updatedAt.compareTo(a.updatedAt);
      });
    }

    return (
      tasks: filtered,
      groups: groups,
      projectNames: projectNames,
      hasAny: tasks.isNotEmpty,
    );
  });
}

DueGroup dueGroupForTask(TaskData task, DateTime now) {
  final due = task.dueDate;
  if (due == null) return DueGroup.noDate;
  final day = DateTime(due.year, due.month, due.day);
  final today = DateTime(now.year, now.month, now.day);
  if (day.isBefore(today)) return DueGroup.overdue;
  if (day.isAtSameMomentAs(today)) return DueGroup.today;
  if (day.isBefore(today.add(const Duration(days: 7)))) {
    return DueGroup.thisWeek;
  }
  return DueGroup.later;
}
