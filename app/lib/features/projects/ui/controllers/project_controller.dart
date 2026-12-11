import 'package:dart_either/dart_either.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/data/repository/project_repository.dart';

part 'project_controller.g.dart';

@riverpod
class ProjectController extends _$ProjectController {
  @override
  Future<ProjectData> build(String projectId) async {
    final result = await ref
        .read(projectRepositoryProvider)
        .getProject(projectId);

    return result.getOrThrow();
  }
}
