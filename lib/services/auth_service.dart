import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final _auth = LocalAuthentication();
  static const _kAppLockEnabled = 'app_lock_enabled';

  /// Cihazda biyometrik kilit özelliği var mı?
  static Future<bool> isBiometricsAvailable() async {
    try {
      final canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final canAuthenticate =
          canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return canAuthenticate;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// App Lock'ı etkinleştir/devre dışı bırak
  static Future<bool> toggleAppLock(bool enable) async {
    // Eğer açmaya çalışıyorsa önce bir doğrulama iste
    if (enable) {
      final authenticated = await authenticate();
      if (!authenticated) return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAppLockEnabled, enable);
    return true;
  }

  /// App Lock şu an açık mı?
  static Future<bool> isAppLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kAppLockEnabled) ?? false;
  }

  /// Biyometrik doğrulama yap
  static Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Uygulamaya erişmek için kimliğinizi doğrulayın',
      );
    } catch (e) {
      return false;
    }
  }
}
