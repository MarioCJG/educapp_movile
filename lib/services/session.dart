import 'package:shared_preferences/shared_preferences.dart';

class Session {
  // Token
  static Future<void> saveToken(String token) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('token', token);
  }
  static Future<String?> token() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString('token');
  }

  // Primer login (si lo necesitas)
  static Future<void> savePrimerLogin(bool v) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool('primer_login', v);
  }
  static Future<bool> isPrimerLogin() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool('primer_login') ?? false;
  }

  // Perfil
  static Future<void> savePerfil({
    required int estudianteId,
    required int cursoId,
    required String nivel,
    required String nombre,
  }) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt('estudiante_id', estudianteId);
    await sp.setInt('curso_id', cursoId);
    await sp.setString('nivel', nivel);
    await sp.setString('nombre', nombre);
  }

  static Future<int?> estudianteId() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getInt('estudiante_id');
  }
  static Future<int?> cursoId() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getInt('curso_id');
  }
  static Future<String?> nivel() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString('nivel');
  }
  static Future<String?> nombre() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString('nombre');
  }

  // Limpieza (logout)
  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove('token');
    await sp.remove('primer_login');
    await sp.remove('estudiante_id');
    await sp.remove('curso_id');
    await sp.remove('nivel');
    await sp.remove('nombre');
  }
}
