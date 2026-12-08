// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_tasks_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tasks for one project. AutoDispose on purpose: it is screen-scoped, so it
/// refetches when the tab mounts and is refreshed with
/// `ref.invalidate(projectTasksProvider(projectId))`.

@ProviderFor(ProjectTasksController)
const projectTasksProvider = ProjectTasksControllerFamily._();

/// Tasks for one project. AutoDispose on purpose: it is screen-scoped, so it
/// refetches when the tab mounts and is refreshed with
/// `ref.invalidate(projectTasksProvider(projectId))`.
final class ProjectTasksControllerProvider
    extends $AsyncNotifierProvider<ProjectTasksController, List<TaskData>> {
  /// Tasks for one project. AutoDispose on purpose: it is screen-scoped, so it
  /// refetches when the tab mounts and is refreshed with
  /// `ref.invalidate(projectTasksProvider(projectId))`.
  const ProjectTasksControllerProvider._({
    required ProjectTasksControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectTasksControllerHash();

  @override
  String toString() {
    return r'projectTasksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProjectTasksController create() => ProjectTasksController();

  @override
  bool operator ==(Object other) {
    return other is ProjectTasksControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectTasksControllerHash() =>
    r'1c1c79f64125229ebf71b374f582c2d1a4fdc911';

/// Tasks for one project. AutoDispose on purpose: it is screen-scoped, so it
/// refetches when the tab mounts and is refreshed with
/// `ref.invalidate(projectTasksProvider(projectId))`.

final class ProjectTasksControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ProjectTasksController,
          AsyncValue<List<TaskData>>,
          List<TaskData>,
          FutureOr<List<TaskData>>,
          String
        > {
  const ProjectTasksControllerFamily._()
    : super(
        retry: null,
        name: r'projectTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Tasks for one project. AutoDispose on purpose: it is screen-scoped, so it
  /// refetches when the tab mounts and is refreshed with
  /// `ref.invalidate(projectTasksProvider(projectId))`.

  ProjectTasksControllerProvider call(String projectId) =>
      ProjectTasksControllerProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectTasksProvider';
}

/// Tasks for one project. AutoDispose on purpose: it is screen-scoped, so it
/// refetches when the tab mounts and is refreshed with
/// `ref.invalidate(projectTasksProvider(projectId))`.

abstract class _$ProjectTasksController extends $AsyncNotifier<List<TaskData>> {
  late final _$args = ref.$arg as String;
  String get projectId => _$args;

  FutureOr<List<TaskData>> build(String projectId);
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build(_$args);
    final ref = this.ref as $Ref<AsyncValue<List<TaskData>>, List<TaskData>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<TaskData>>, List<TaskData>>,
              AsyncValue<List<TaskData>>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
