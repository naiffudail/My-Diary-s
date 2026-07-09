import 'package:local_auth/local_auth.dart';

class BiometricService {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Returns true if the device supports biometrics and has them enrolled
  static Future<bool> isAvailable() async {
    final canCheck = await _auth.canCheckBiometrics;
    final isDeviceSupported = await _auth.isDeviceSupported();
    return canCheck && isDeviceSupported;
  }

  /// Prompts the user to authenticate. Returns true on success.
  static Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Unlock your Diary',
        options: const AuthenticationOptions(
          biometricOnly: false, // allows PIN fallback too
          stickyAuth: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}