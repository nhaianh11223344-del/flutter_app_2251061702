import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _kCustomerId = 'customerId';
  static const _kEmail = 'email';
  static const _kRole = 'role';

  Future<void> saveSession({required String customerId, required String email, required String role}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCustomerId, customerId);
    await prefs.setString(_kEmail, email);
    await prefs.setString(_kRole, role);
  }

  Future<String?> getCustomerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kCustomerId);
  }

  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kEmail);
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kRole);
  }

  Future<bool> isAdmin() async {
    return (await getRole()) == 'admin';
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCustomerId);
    await prefs.remove(_kEmail);
    await prefs.remove(_kRole);
  }
}
