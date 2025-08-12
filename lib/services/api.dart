import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class Api {
  static String get base {
    if (kIsWeb) return 'http://localhost:3000';           // Flutter Web
    if (Platform.isAndroid) return 'http://10.0.2.2:3000';// Emulador Android
    return 'http://localhost:3000';                        // iOS sim / desktop
  }

  static Map<String, String> _headers({String? token}) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  static Future<dynamic> get(String path, {String? token}) async {
    final r = await http.get(Uri.parse('$base$path'), headers: _headers(token: token));
    return _decode(r);
  }

  static Future<dynamic> post(String path, Map body, {String? token}) async {
    final r = await http.post(
      Uri.parse('$base$path'),
      headers: _headers(token: token),
      body: jsonEncode(body),
    );
    return _decode(r);
  }

  static dynamic _decode(http.Response r) {
    final data = r.body.isEmpty ? null : jsonDecode(r.body);
    if (r.statusCode >= 200 && r.statusCode < 300) return data;
    throw Exception(data is Map && data['error'] != null ? data['error'] : 'Error ${r.statusCode}');
  }
}
