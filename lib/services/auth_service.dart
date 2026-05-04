import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _tokenKey = "access_token";
  static const String _loginTimeKey = "login_time";
  static const String _roleKey = "user_role";
  static const String _onboardingKey = "seen_onboarding";

////////////////////////////////////////////////////////////
  /// ONBOARDING
////////////////////////////////////////////////////////////

  static Future<void> setOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  static Future<bool> isOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

////////////////////////////////////////////////////////////
  /// SAVE TOKEN + ROLE + LOGIN TIME
////////////////////////////////////////////////////////////

  static Future<void> saveLogin({
    required String token,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, token);
    await prefs.setString(_roleKey, role);

    /// save login timestamp
    await prefs.setInt(
      _loginTimeKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

////////////////////////////////////////////////////////////
  /// GET TOKEN
////////////////////////////////////////////////////////////

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

////////////////////////////////////////////////////////////
  /// GET ROLE
////////////////////////////////////////////////////////////

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

////////////////////////////////////////////////////////////
  /// CHECK LOGIN STATUS (1 HOUR SESSION)
////////////////////////////////////////////////////////////

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString(_tokenKey);
    final loginTime = prefs.getInt(_loginTimeKey);

    if (token == null || loginTime == null) {
      return false;
    }

    final currentTime = DateTime.now().millisecondsSinceEpoch;

    /// 1 hour in milliseconds
    const oneHour = 60 * 60 * 1000;

    /// session expired
    if (currentTime - loginTime > oneHour) {
      await logout();
      return false;
    }

    return true;
  }

////////////////////////////////////////////////////////////
  /// LOGOUT
////////////////////////////////////////////////////////////

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_loginTimeKey);
    await prefs.remove(_roleKey);
  }
}
