// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'projects_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in user's project list. AutoDispose on purpose: it is
/// screen-scoped, so it refetches on mount and is refreshed with
/// `ref.invalidate(projectsProvider)`.

@ProviderFor(ProjectsController)
const projectsProvider = ProjectsControllerProvider._();

/// The signed-in user's project list. AutoDispose on purpose: it is
/// screen-scoped, so it refetches on mount and is refreshed with
/// `ref.invalidate(projectsProvider)`.
final class ProjectsControllerProvider
    extends $AsyncNotifierProvider<ProjectsController, List<ProjectData>> {
  /// The signed-in user's project list. AutoDispose on purpose: it is
  /// screen-scoped, so it refetches on mount and is refreshed with
  /// `ref.invalidate(projectsProvider)`.
  const ProjectsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectsControllerHash();

  @$internal
  @override
  ProjectsController create() => ProjectsController();
}

String _$projectsControllerHash() =>
    r'08e38758e957b3635d7acf6cabc0ccc7c0d83568';

/// The signed-in user's project list. AutoDispose on purpose: it is
/// screen-scoped, so it refetches on mount and is refreshed with
/// `ref.invalidate(projectsProvider)`.

abstract class _$ProjectsController extends $AsyncNotifier<List<ProjectData>> {
  FutureOr<List<ProjectData>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref =
        this.ref as $Ref<AsyncValue<List<ProjectData>>, List<ProjectData>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<ProjectData>>, List<ProjectData>>,
              AsyncValue<List<ProjectData>>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
