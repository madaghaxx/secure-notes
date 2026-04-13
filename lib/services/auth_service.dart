import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum AuthFailureReason {
  unavailable,
  notEnrolled,
  failedOrCancelled,
  platformError,
  unknown,
}

class AuthResult {
  final bool isAuthenticated;
  final AuthFailureReason? failureReason;
  final String? details;

  const AuthResult({
    required this.isAuthenticated,
    this.failureReason,
    this.details,
  });
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();
  final LocalAuthentication _localAuthentication = LocalAuthentication();

  Future<AuthResult> authenticate() async {
    try {
      final isDeviceSupported = await _localAuthentication.isDeviceSupported();
      final canCheckBiometrics = await _localAuthentication.canCheckBiometrics;

      if (!isDeviceSupported || !canCheckBiometrics) {
        return const AuthResult(
          isAuthenticated: false,
          failureReason: AuthFailureReason.unavailable,
        );
      }

      final availableBiometrics = await _localAuthentication
          .getAvailableBiometrics();
      final hasFaceOrFingerprint =
          availableBiometrics.contains(BiometricType.face) ||
          availableBiometrics.contains(BiometricType.fingerprint) ||
          availableBiometrics.contains(BiometricType.strong) ||
          availableBiometrics.contains(BiometricType.weak);

      if (!hasFaceOrFingerprint) {
        return const AuthResult(
          isAuthenticated: false,
          failureReason: AuthFailureReason.notEnrolled,
        );
      }

      final isAuthenticated = await _localAuthentication.authenticate(
        localizedReason: 'Authenticate to access your secure notes',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
          sensitiveTransaction: true,
        ),
      );

      if (!isAuthenticated) {
        return const AuthResult(
          isAuthenticated: false,
          failureReason: AuthFailureReason.failedOrCancelled,
        );
      }

      return const AuthResult(isAuthenticated: true);
    } on PlatformException catch (error) {
      return AuthResult(
        isAuthenticated: false,
        failureReason: AuthFailureReason.platformError,
        details: error.message,
      );
    } catch (_) {
      return const AuthResult(
        isAuthenticated: false,
        failureReason: AuthFailureReason.unknown,
      );
    }
  }
}
