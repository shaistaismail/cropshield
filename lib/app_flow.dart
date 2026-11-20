import 'package:shared_preferences/shared_preferences.dart';

/// Is device par kabhi account bana ya login hua ya nahi, yeh yaad rakhta hai.
/// Splash screen isi se faisla karti hai ke Signup dikhana hai ya Login.
class AppFlow {
  static const _key = 'account_created';

  static Future<bool> hasAccount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Signup kamyab hone par ya pehli baar login hone par chalayein
  static Future<void> markAccountCreated() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
    } catch (_) {}
  }
}