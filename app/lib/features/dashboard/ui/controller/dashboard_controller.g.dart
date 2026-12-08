// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DashboardFilter)
const dashboardFilterProvider = DashboardFilterProvider._();

final class DashboardFilterProvider
    extends $NotifierProvider<DashboardFilter, ProjectFilter> {
  const DashboardFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardFilterHash();

  @$internal
  @override
  DashboardFilter create() => DashboardFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProjectFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProjectFilter>(value),
    );
  }
}

String _$dashboardFilterHash() => r'79948432543b1d54259cf461f3174468b718705b';

abstract class _$DashboardFilter extends $Notifier<ProjectFilter> {
  ProjectFilter build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<ProjectFilter, ProjectFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProjectFilter, ProjectFilter>,
              ProjectFilter,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(DashboardSearchQuery)
const dashboardSearchQueryProvider = DashboardSearchQueryProvider._();

final class DashboardSearchQueryProvider
    extends $NotifierProvider<DashboardSearchQuery, String> {
  const DashboardSearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardSearchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardSearchQueryHash();

  @$internal
  @override
  DashboardSearchQuery create() => DashboardSearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$dashboardSearchQueryHash() =>
    r'3259821c9f2f586d1fcb3992fb860f4169184eb6';

abstract class _$DashboardSearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// Filters [projectsProvider] by status and search query, drops archived
/// projects, then splits into Recents (activity within 7 days, capped at 3,
/// falling back to the 3 most recent) and Older.

@ProviderFor(filteredProjects)
const filteredProjectsProvider = FilteredProjectsProvider._();

/// Filters [projectsProvider] by status and search query, drops archived
/// projects, then splits into Recents (activity within 7 days, capped at 3,
/// falling back to the 3 most recent) and Older.

final class FilteredProjectsProvider
    extends
        $FunctionalProvider<
          AsyncValue<DashboardProjectsView>,
          AsyncValue<DashboardProjectsView>,
          AsyncValue<DashboardProjectsView>
        >
    with $Provider<AsyncValue<DashboardProjectsView>> {
  /// Filters [projectsProvider] by status and search query, drops archived
  /// projects, then splits into Recents (activity within 7 days, capped at 3,
  /// falling back to the 3 most recent) and Older.
  const FilteredProjectsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredProjectsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredProjectsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<DashboardProjectsView>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<DashboardProjectsView> create(Ref ref) {
    return filteredProjects(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<DashboardProjectsView> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<DashboardProjectsView>>(
        value,
      ),
    );
  }
}

String _$filteredProjectsHash() => r'e24c4becbe999caf9fc1aafa2129299802e994f4';
