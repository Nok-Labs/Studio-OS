// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the end of a session.
///
/// Sits at feature level, not under a screen: logging out is an app-wide
/// operation, and any screen that offers it (dashboard, account, shell) goes
/// through the same path.

@ProviderFor(SessionController)
const sessionProvider = SessionControllerProvider._();

/// Owns the end of a session.
///
/// Sits at feature level, not under a screen: logging out is an app-wide
/// operation, and any screen that offers it (dashboard, account, shell) goes
/// through the same path.
final class SessionControllerProvider
    extends $NotifierProvider<SessionController, void> {
  /// Owns the end of a session.
  ///
  /// Sits at feature level, not under a screen: logging out is an app-wide
  /// operation, and any screen that offers it (dashboard, account, shell) goes
  /// through the same path.
  const SessionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionControllerHash();

  @$internal
  @override
  SessionController create() => SessionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$sessionControllerHash() => r'86a1fd40717d518760dc456bf8554c5cd9ce4a63';

/// Owns the end of a session.
///
/// Sits at feature level, not under a screen: logging out is an app-wide
/// operation, and any screen that offers it (dashboard, account, shell) goes
/// through the same path.

abstract class _$SessionController extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  void runBuild() {
    build();
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    element.handleValue(ref, null);
  }
}
