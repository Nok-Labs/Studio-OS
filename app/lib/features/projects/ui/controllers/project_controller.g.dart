// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ProjectController)
const projectControllerProvider = ProjectControllerFamily._();

final class ProjectControllerProvider
    extends $AsyncNotifierProvider<ProjectController, ProjectData> {
  const ProjectControllerProvider._({
    required ProjectControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectControllerHash();

  @override
  String toString() {
    return r'projectControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProjectController create() => ProjectController();

  @override
  bool operator ==(Object other) {
    return other is ProjectControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectControllerHash() => r'4054b3ef354876c94d3525e852eaff42d36c077a';

final class ProjectControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ProjectController,
          AsyncValue<ProjectData>,
          ProjectData,
          FutureOr<ProjectData>,
          String
        > {
  const ProjectControllerFamily._()
    : super(
        retry: null,
        name: r'projectControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ProjectControllerProvider call(String projectId) =>
      ProjectControllerProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectControllerProvider';
}

abstract class _$ProjectController extends $AsyncNotifier<ProjectData> {
  late final _$args = ref.$arg as String;
  String get projectId => _$args;

  FutureOr<ProjectData> build(String projectId);
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build(_$args);
    final ref = this.ref as $Ref<AsyncValue<ProjectData>, ProjectData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProjectData>, ProjectData>,
              AsyncValue<ProjectData>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
