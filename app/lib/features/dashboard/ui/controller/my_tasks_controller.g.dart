// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_tasks_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tasks assigned to the signed-in user across live projects.

@ProviderFor(MyTasksController)
const myTasksProvider = MyTasksControllerProvider._();

/// Tasks assigned to the signed-in user across live projects.
final class MyTasksControllerProvider
    extends $AsyncNotifierProvider<MyTasksController, List<TaskData>> {
  /// Tasks assigned to the signed-in user across live projects.
  const MyTasksControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTasksControllerHash();

  @$internal
  @override
  MyTasksController create() => MyTasksController();
}

String _$myTasksControllerHash() => r'477a8433dd2530a190e5e02df2ea14090471af59';

/// Tasks assigned to the signed-in user across live projects.

abstract class _$MyTasksController extends $AsyncNotifier<List<TaskData>> {
  FutureOr<List<TaskData>> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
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

@ProviderFor(MyTaskQuery)
const myTaskQueryProvider = MyTaskQueryProvider._();

final class MyTaskQueryProvider extends $NotifierProvider<MyTaskQuery, String> {
  const MyTaskQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTaskQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTaskQueryHash();

  @$internal
  @override
  MyTaskQuery create() => MyTaskQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$myTaskQueryHash() => r'8edd91bbae77b875d7af9706d81c6036438ca6bd';

abstract class _$MyTaskQuery extends $Notifier<String> {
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

@ProviderFor(MyTaskStatusFilter)
const myTaskStatusFilterProvider = MyTaskStatusFilterProvider._();

final class MyTaskStatusFilterProvider
    extends $NotifierProvider<MyTaskStatusFilter, MyTaskStatus> {
  const MyTaskStatusFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTaskStatusFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTaskStatusFilterHash();

  @$internal
  @override
  MyTaskStatusFilter create() => MyTaskStatusFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MyTaskStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MyTaskStatus>(value),
    );
  }
}

String _$myTaskStatusFilterHash() =>
    r'1f52c09d76114ef0c1d9d02c35caf7e65c4ea7ef';

abstract class _$MyTaskStatusFilter extends $Notifier<MyTaskStatus> {
  MyTaskStatus build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<MyTaskStatus, MyTaskStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MyTaskStatus, MyTaskStatus>,
              MyTaskStatus,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(MyTaskProjectFilter)
const myTaskProjectFilterProvider = MyTaskProjectFilterProvider._();

final class MyTaskProjectFilterProvider
    extends $NotifierProvider<MyTaskProjectFilter, String?> {
  const MyTaskProjectFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTaskProjectFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTaskProjectFilterHash();

  @$internal
  @override
  MyTaskProjectFilter create() => MyTaskProjectFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$myTaskProjectFilterHash() =>
    r'7e04cbaccbe8c9fdffa8791625ba4ec63234f79c';

abstract class _$MyTaskProjectFilter extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(MyTaskViewMode)
const myTaskViewModeProvider = MyTaskViewModeProvider._();

final class MyTaskViewModeProvider
    extends $NotifierProvider<MyTaskViewMode, TaskViewMode?> {
  const MyTaskViewModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTaskViewModeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTaskViewModeHash();

  @$internal
  @override
  MyTaskViewMode create() => MyTaskViewMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskViewMode? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskViewMode?>(value),
    );
  }
}

String _$myTaskViewModeHash() => r'dc65e762e62fe768112f8c0cb4be94ea9434b23a';

abstract class _$MyTaskViewMode extends $Notifier<TaskViewMode?> {
  TaskViewMode? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<TaskViewMode?, TaskViewMode?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TaskViewMode?, TaskViewMode?>,
              TaskViewMode?,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

/// Filters and groups my tasks. All presentation decisions live here so the
/// screen only renders the result.

@ProviderFor(myTasksView)
const myTasksViewProvider = MyTasksViewProvider._();

/// Filters and groups my tasks. All presentation decisions live here so the
/// screen only renders the result.

final class MyTasksViewProvider
    extends
        $FunctionalProvider<
          AsyncValue<MyTasksView>,
          AsyncValue<MyTasksView>,
          AsyncValue<MyTasksView>
        >
    with $Provider<AsyncValue<MyTasksView>> {
  /// Filters and groups my tasks. All presentation decisions live here so the
  /// screen only renders the result.
  const MyTasksViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myTasksViewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myTasksViewHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<MyTasksView>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<MyTasksView> create(Ref ref) {
    return myTasksView(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<MyTasksView> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<MyTasksView>>(value),
    );
  }
}

String _$myTasksViewHash() => r'e97fa366ed8d06732c248ae13924663035a5f7ae';
