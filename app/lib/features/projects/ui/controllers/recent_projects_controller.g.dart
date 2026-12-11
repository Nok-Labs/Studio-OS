// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recent_projects_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RecentProjectsController)
const recentProjectsControllerProvider = RecentProjectsControllerProvider._();

final class RecentProjectsControllerProvider
    extends
        $AsyncNotifierProvider<RecentProjectsController, List<ProjectData>> {
  const RecentProjectsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentProjectsControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentProjectsControllerHash();

  @$internal
  @override
  RecentProjectsController create() => RecentProjectsController();
}

String _$recentProjectsControllerHash() =>
    r'947d9eec00f9e4179f55fc29da4c891d8190297f';

abstract class _$RecentProjectsController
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
