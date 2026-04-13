import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class AuthResult {
  final bool isAuthenticated;
  final String? message;

  const AuthResult({required this.isAuthenticated, this.message});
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
          message: 'Biometric authentication is not available on this device.',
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
          message:
              'No face or fingerprint biometrics are enrolled on this device.',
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
          message: 'Authentication was cancelled or failed. Please try again.',
        );
      }

      return const AuthResult(isAuthenticated: true);
    } on PlatformException catch (error) {
      return AuthResult(
        isAuthenticated: false,
        message:
            error.message ?? 'Authentication failed due to a platform error.',
      );
    } catch (_) {
      return const AuthResult(
        isAuthenticated: false,
        message: 'Something went wrong during authentication.',
      );
    }
  }
}
