import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const authBase = 'https://teinso.duckdns.org';
const _storage = FlutterSecureStorage();

class AuthService {
  static Future<bool> login(String user, String pass) async {
    try {
      final r = await http.post(Uri.parse('$authBase/api/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'username': user, 'password': pass}));
      if (r.statusCode != 200) return false;
      await _storage.write(key: 'token', value: jsonDecode(r.body)['token']);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> isLoggedIn() async {
    final t = await _storage.read(key: 'token');
    if (t == null) return false;
    try {
      final r = await http.get(Uri.parse('$authBase/api/me'),
          headers: {'Authorization': 'Bearer $t'});
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<void> logout() async {
    final t = await _storage.read(key: 'token');
    if (t != null) {
      try {
        await http.post(Uri.parse('$authBase/api/logout'),
            headers: {'Authorization': 'Bearer $t'});
      } catch (_) {}
    }
    await _storage.delete(key: 'token');
  }
}