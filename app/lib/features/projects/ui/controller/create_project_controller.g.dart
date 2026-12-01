// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_project_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CreateProjectController)
const createProjectControllerProvider = CreateProjectControllerProvider._();

final class CreateProjectControllerProvider
    extends $AsyncNotifierProvider<CreateProjectController, void> {
  const CreateProjectControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createProjectControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createProjectControllerHash();

  @$internal
  @override
  CreateProjectController create() => CreateProjectController();
}

String _$createProjectControllerHash() =>
    r'6f64aaf88b76bc202887ed585becfe20ae61da85';

abstract class _$CreateProjectController extends $AsyncNotifier<void> {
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
