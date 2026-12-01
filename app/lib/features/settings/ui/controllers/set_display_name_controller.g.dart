// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'set_display_name_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SetDisplayNameController)
const setDisplayNameControllerProvider = SetDisplayNameControllerProvider._();

final class SetDisplayNameControllerProvider
    extends $AsyncNotifierProvider<SetDisplayNameController, void> {
  const SetDisplayNameControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setDisplayNameControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setDisplayNameControllerHash();

  @$internal
  @override
  SetDisplayNameController create() => SetDisplayNameController();
}

String _$setDisplayNameControllerHash() =>
    r'6f2c6a248805961cd8f2a7e4844ce120690795e2';

abstract class _$SetDisplayNameController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    build();
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleValue(ref, null);
  }
}
