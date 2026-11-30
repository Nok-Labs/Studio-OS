import 'package:dart_either/dart_either.dart';
import 'package:studio_os/core/errors/error_mapper.dart';
import 'package:studio_os/core/storage/secure_storage.dart';
import 'package:studio_os/features/auth/data/models/forgot_password.dart';
import 'package:studio_os/features/auth/data/models/login.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/auth/data/models/register.dart';
import 'package:studio_os/features/auth/data/models/verify.dart';
import 'package:studio_os/features/auth/data/remote/auth_remote.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_repository.g.dart';

class AuthRepository {
  final AuthRemote _remote;
  final SecureStorage _storage;

  AuthRepository(this._remote, this._storage);

  Future<Either<Failure, RegisterResponse>> register(
    RegisterRequest request,
  ) async {
    // No tokens to save on signup (requires OTP verification first)
    return await _remote.signup(request);
  }

  Future<Either<Failure, LoginResponse>> login(LoginRequest request) async {
    final result = await _remote.login(request);

    return result.fold(
      ifLeft: (failure) => Left(failure),
      ifRight: (response) async {
        await _storage.saveTokens(
          accessToken: response.data.accessToken,
          refreshToken: response.data.refreshToken,
        );
        return Right(response);
      },
    );
  }

  Future<Either<Failure, VerifyResponse>> verifyOtp(
    VerifyRequest request,
  ) async {
    final result = await _remote.verifyOtp(request);

    return result.fold(
      ifLeft: (failure) => Left(failure),
      ifRight: (response) async {
        await _storage.saveTokens(
          accessToken: response.data.accessToken,
          refreshToken: response.data.refreshToken,
        );
        return Right(response);
      },
    );
  }

  Future<Either<Failure, void>> resendOtp(ResendOtpRequest request) async {
    return await _remote.resendOtp(request);
  }

  Future<Either<Failure, void>> forgotPassword(
    ForgotPasswordRequest request,
  ) async {
    return await _remote.forgotPassword(request);
  }

  Future<Either<Failure, void>> resetPassword(
    ResetPasswordRequest request,
  ) async {
    return await _remote.resetPassword(request);
  }

  /// Ends the session: revokes the refresh token server-side, then clears the
  /// local tokens.
  ///
  /// Local tokens are cleared even when the call fails — a user who taps log
  /// out ends up logged out, not stuck because the network is down. The server
  /// call is best effort; the token still expires on its own.
  Future<void> logout() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _remote.logout(refreshToken);
    }
    await _storage.clearTokens();
  }

  /// Fetches the caller's identity from the server. The onboarding gate and
  /// the account screen both read this; it never touches tokens.
  Future<Either<Failure, ProfileData>> getMe() async {
    final result = await _remote.getProfile();
    return result.fold(
      ifLeft: (failure) => Left(failure),
      ifRight: (response) => Right(response.data),
    );
  }

  /// Partial profile update. Returns the server's fresh copy of the profile —
  /// prefer it over merging locally, so the app satisfies what's stored.
  Future<Either<Failure, ProfileData>> updateMe(
    ProfileUpdateRequest request,
  ) async {
    final result = await _remote.updateMe(request);
    return result.fold(
      ifLeft: (failure) => Left(failure),
      ifRight: (response) => Right(response.data),
    );
  }

  /// Permanently deletes the account and clears local credentials.
  Future<Either<Failure, void>> deleteMe() async {
    final result = await _remote.deleteMe();
    await _storage.clearTokens();
    return result;
  }

  /// Changes password for the authenticated user.
  Future<Either<Failure, void>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    return await _remote.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }
}

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository(
    ref.watch(authRemoteProvider),
    ref.watch(secureStorageProvider),
    //ref.watch(secureStorageProvider),
  );
}
