import 'dart:async';

import 'package:dart_either/dart_either.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/core/errors/error_mapper.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/data/models/task.dart';
import 'package:studio_os/features/projects/data/repository/project_repository.dart';

part 'home_controller.g.dart';

typedef HomeSnapshot = ({
  List<TaskData> needsAttention,
  List<TaskData> inFlight,
  List<ProjectData> projects,
});

@riverpod
class HomeController extends _$HomeController {
  @override
  Future<HomeSnapshot> build() async {
    final repo = ref.read(projectRepositoryProvider);

    final (needs, inFlight, projects) = await (
      repo.listMyTasks(due: 'overdue,today', limit: 5),
      repo.listMyTasks(due: 'this_week,later', limit: 3),
      repo.listProjects(sort: 'last_activity_at', limit: 3),
    ).wait;

    return (
      needsAttention: needs.getOrThrow(),
      inFlight: inFlight.getOrThrow(),
      projects: projects.getOrThrow(),
    );
  }

  Future<Either<Failure, ProjectData>> createProject(String name) async {
    final result = await ref
        .read(projectRepositoryProvider)
        .createProject(CreateProjectRequest(name: name));

    if (result.isRight) ref.invalidateSelf();

    return result;
  }
}
