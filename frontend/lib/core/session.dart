import 'package:shared_preferences/shared_preferences.dart';

class Session {
  static Future<void> save(Map u) async {
    final sp = await SharedPreferences.getInstance();
    sp.setInt("id", int.parse(u['id'].toString()));
    sp.setString("role", u['role']);
  }

  static Future<Map?> get() async {
    final sp = await SharedPreferences.getInstance();
    if (!sp.containsKey("id")) return null;
    return {"id": sp.getInt("id"), "role": sp.getString("role")};
  }

  static Future<void> logout() async {
    final sp = await SharedPreferences.getInstance();
    await sp.clear();
  }
}