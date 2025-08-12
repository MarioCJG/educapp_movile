import 'package:flutter/material.dart';
import '../services/api.dart';
import '../services/session.dart';
import 'play_trivia_page.dart';
import 'resultado_intento_page.dart';

class ActividadesPage extends StatefulWidget {
  const ActividadesPage({super.key});
  @override
  State<ActividadesPage> createState() => _ActividadesPageState();
}

class _ActividadesPageState extends State<ActividadesPage> {
  List actividades = [];
  bool loading = true;
  String? error;
  String? nivel;
  int? estudianteId;
  String? token;

  Future<void> _load() async {
    setState(() => loading = true);
    try {
      token = await Session.token();
      nivel = await Session.nivel();
      estudianteId = await Session.estudianteId();
      if (nivel == null) throw Exception('Nivel no disponible');

      final data = await Api.get('/actividades?nivel=$nivel', token: token);
      setState(() {
        actividades = (data as List);
        error = actividades.isEmpty ? 'No hay actividades disponibles.' : null;
      });
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _abrirActividad(Map act) async {
    try {
      final estId = estudianteId;
      if (estId == null) throw Exception('Estudiante no identificado');

      // 1) Consultar estado
      final estado = await Api.get(
          '/intentos/estado?estudiante_id=$estId&actividad_id=${act['id']}',
          token: token);

      if (estado['existe'] == true) {
        // Ya hay intento: ir a detalle de resultado
        final intento = estado['intento'];
        if (!mounted) return;
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ResultadoIntentoPage(
                actividad: act,
                intento: intento,
              ),
            ));
        return;
      }

      // 2) Iniciar nuevo intento
      final res = await Api.post('/intentos/start',
          {'estudiante_id': estId, 'actividad_id': act['id']},
          token: token);
      final intentoId = res['intento_id'];

      if (!mounted) return;
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlayTriviaPage(
              actividadId: act['id'],
              intentoId: intentoId,
            ),
          ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Actividades')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : (error != null)
              ? Center(child: Text(error!))
              : ListView.separated(
                  itemCount: actividades.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final a = actividades[i] as Map;
                    return ListTile(
                      title: Text(a['titulo'] ?? ''),
                      subtitle:
                          Text('${a['nivel']} • base ${a['puntos_base']} pts'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _abrirActividad(a),
                    );
                  },
                ),
    );
  }
}
