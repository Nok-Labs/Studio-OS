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
    r'7427a92b6cf3b9bbfa2f2fa656523ddd7f1b10ca';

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

/// Owner-only archived projects, newest archive first.

@ProviderFor(ArchivedProjectsController)
const archivedProjectsProvider = ArchivedProjectsControllerProvider._();

/// Owner-only archived projects, newest archive first.
final class ArchivedProjectsControllerProvider
    extends
        $AsyncNotifierProvider<ArchivedProjectsController, List<ProjectData>> {
  /// Owner-only archived projects, newest archive first.
  const ArchivedProjectsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'archivedProjectsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$archivedProjectsControllerHash();

  @$internal
  @override
  ArchivedProjectsController create() => ArchivedProjectsController();
}

String _$archivedProjectsControllerHash() =>
    r'7ed6c7e36b463ebfc660a99b913492cdbf40daa0';

/// Owner-only archived projects, newest archive first.

abstract class _$ArchivedProjectsController
    extends $AsyncNotifier<List<ProjectData>> {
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
