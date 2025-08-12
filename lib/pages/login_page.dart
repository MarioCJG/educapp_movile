import 'package:flutter/material.dart';
import '../services/api.dart';
import '../services/session.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> _login() async {
    setState(() { loading = true; error = null; });
    try {
      // 1) login
      final res = await Api.post('/auth/login', {
        'email': emailC.text.trim(),
        'password': passC.text,
      });
      final token = res['token'] as String?;
      if (token == null) throw Exception('Sin token');

      await Session.saveToken(token);
      await Session.savePrimerLogin(res['primer_login'] == true);

      // 2) perfil
      final perfil = await Api.get('/auth/perfil', token: token);
      await Session.savePerfil(
        estudianteId: perfil['estudiante_id'],
        cursoId: perfil['curso_id'],
        nivel: perfil['nivel'],
        nombre: (perfil['nombre'] ?? '').toString(),
      );

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=> const HomePage()));
    } catch (e) {
      setState(()=> error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(()=> loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('educapp_movile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextField(controller: emailC, decoration: const InputDecoration(labelText: 'Email')),
                TextField(controller: passC, decoration: const InputDecoration(labelText: 'Contraseña'), obscureText: true),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading? null : _login,
                    child: Text(loading ? 'Ingresando...' : 'Ingresar'),
                  ),
                ),
                if (error != null) Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!, style: const TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
