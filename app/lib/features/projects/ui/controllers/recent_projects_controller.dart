import 'package:dart_either/dart_either.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/data/repository/project_repository.dart';

part 'recent_projects_controller.g.dart';

@riverpod
class RecentProjectsController extends _$RecentProjectsController {
  @override
  Future<List<ProjectData>> build() async {
    final result = await ref
        .read(projectRepositoryProvider)
        .listProjects(sort: 'last_activity_at', limit: 4);

    return result.getOrThrow();
  }
}
