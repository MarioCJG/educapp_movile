import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api.dart';
import '../services/session.dart';

class PlayTriviaPage extends StatefulWidget {
  final int actividadId;
  final int intentoId;
  const PlayTriviaPage({super.key, required this.actividadId, required this.intentoId});

  @override
  State<PlayTriviaPage> createState() => _PlayTriviaPageState();
}

class _PlayTriviaPageState extends State<PlayTriviaPage> {
  bool loading = true;
  String? error;
  String? token;

  String titulo = '';
  int puntosBase = 100;
  List preguntas = []; // [{texto, opciones[], respuesta:int}]
  int idx = 0;         // pregunta actual
  List<int?> marcadas = []; // índice marcado por pregunta

  int correctas = 0;
  late final Stopwatch chrono;
  Timer? _uiTimer;

  @override
  void initState() {
    super.initState();
    chrono = Stopwatch()..start();
    _load();
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(()=> loading = true);
    try {
      token = await Session.token();
      final data = await Api.get('/actividades/${widget.actividadId}', token: token);

      titulo = (data['titulo'] ?? '').toString();
      puntosBase = (data['puntos_base'] ?? 100) as int;

      final contenido = data['contenido'];
      // contenido viene como Map ya decodificado, pero si llegara como String:
      final Map<String, dynamic> cont = (contenido is String)
          ? jsonDecode(contenido) as Map<String, dynamic>
          : Map<String, dynamic>.from(contenido as Map);

      preguntas = List<Map<String, dynamic>>.from(cont['preguntas'] as List);
      marcadas = List<int?>.filled(preguntas.length, null);

      // timer para refrescar cronómetro en UI opcional
      _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState((){});
      });

      setState(()=> loading = false);
    } catch (e) {
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
        loading = false;
      });
    }
  }

  void _siguiente() {
    // validar selección
    final sel = marcadas[idx];
    if (sel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una opción')),
      );
      return;
    }

    // contar correcta en el momento
    final correcta = preguntas[idx]['respuesta'] as int? ?? -1;
    if (sel == correcta) correctas++;

    if (idx < preguntas.length - 1) {
      setState(()=> idx++);
    } else {
      _finalizar();
    }
  }

  Future<void> _finalizar() async {
    chrono.stop();
    final duracionSeg = chrono.elapsed.inSeconds;
    final total = preguntas.length;

    // Puntaje proporcional al % de acierto
    final score = ((puntosBase * (correctas / total)).round());

    try {
      await Api.post('/intentos/finish', {
        'intento_id'      : widget.intentoId,
        'score'           : score,
        'correctas'       : correctas,
        'total_preguntas' : total,
        'duracion_seg'    : duracionSeg,
        'data'            : {
          'respuestas': marcadas,
        }
      }, token: token);

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Resultado'),
          content: Text('Correctas: $correctas/$total\nPuntaje: $score'),
          actions: [
            TextButton(onPressed: ()=> Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.pop(context); // volver a la lista
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al finalizar: ${e.toString().replaceFirst('Exception: ', '')}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (error != null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(error!)));
    }

    final q = preguntas[idx] as Map<String, dynamic>;
    final opciones = List<String>.from(q['opciones'] as List);
    final sel = marcadas[idx];

    final mm = (chrono.elapsed.inSeconds ~/ 60).toString().padLeft(2, '0');
    final ss = (chrono.elapsed.inSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Center(child: Text('$mm:$ss')),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(value: (idx + 1) / preguntas.length),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pregunta ${idx + 1}/${preguntas.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Base: $puntosBase pts'),
              ],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                q['texto']?.toString() ?? '',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(opciones.length, (i) {
              return Card(
                child: RadioListTile<int>(
                  value: i,
                  groupValue: sel,
                  onChanged: (v) => setState(()=> marcadas[idx] = v),
                  title: Text(opciones[i]),
                ),
              );
            }),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: idx == 0 ? null : () => setState(()=> idx--),
                    child: const Text('Anterior'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _siguiente,
                    child: Text(idx < preguntas.length - 1 ? 'Siguiente' : 'Finalizar'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
