import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  // Check if biometric is available
  Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  // Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  // Check if device supports authentication
  Future<bool> isDeviceSupported() async {
    try {
      final canCheckBio = await _localAuth.canCheckBiometrics;
      return canCheckBio;
    } catch (e) {
      return false;
    }
  }

  // Authenticate with biometric
  Future<bool> authenticate() async {
    try {
      final isAvailable = await isBiometricAvailable();
      
      if (!isAvailable) {
        return false;
      }

      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Scan your fingerprint or face to unlock Task Manager',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      return isAuthenticated;
    } catch (e) {
      return false;
    }
  }

  // Save biometric credentials
  Future<void> saveBiometricCredentials({
    required String email,
    required String password,
  }) async {
    try {
      await _secureStorage.write(
        key: 'biometric_email',
        value: email,
      );
      await _secureStorage.write(
        key: 'biometric_password',
        value: password,
      );
      await _secureStorage.write(
        key: 'biometric_enabled',
        value: 'true',
      );
    } catch (e) {
      throw Exception('Failed to save biometric credentials: $e');
    }
  }

  // Get saved biometric credentials
  Future<Map<String, String>?> getBiometricCredentials() async {
    try {
      final email = await _secureStorage.read(key: 'biometric_email');
      final password = await _secureStorage.read(key: 'biometric_password');
      final enabled = await _secureStorage.read(key: 'biometric_enabled');

      if (email != null && password != null && enabled == 'true') {
        return {'email': email, 'password': password};
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Check if biometric is enabled
  Future<bool> isBiometricEnabled() async {
    try {
      final enabled = await _secureStorage.read(key: 'biometric_enabled');
      return enabled == 'true';
    } catch (e) {
      return false;
    }
  }

  // Disable biometric
  Future<void> disableBiometric() async {
    try {
      await _secureStorage.delete(key: 'biometric_email');
      await _secureStorage.delete(key: 'biometric_password');
      await _secureStorage.delete(key: 'biometric_enabled');
    } catch (e) {
      throw Exception('Failed to disable biometric: $e');
    }
  }
}
