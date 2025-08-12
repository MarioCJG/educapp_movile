import 'package:flutter/material.dart';

class ResultadoIntentoPage extends StatelessWidget {
  final Map actividad;
  final Map intento;
  const ResultadoIntentoPage({super.key, required this.actividad, required this.intento});

  @override
  Widget build(BuildContext context) {
    final titulo = actividad['titulo'] ?? '';
    final score = intento['score'] ?? 0;
    final correctas = intento['correctas'] ?? 0;
    final total = intento['total_preguntas'] ?? 0;
    final estado = (intento['estado'] ?? '').toString();
    final started = (intento['started_at'] ?? '').toString();
    final finished = (intento['finished_at'] ?? '').toString();

    return Scaffold(
      appBar: AppBar(title: const Text('Resultado de la actividad')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Estado: $estado'),
                Text('Puntaje: $score'),
                Text('Correctas: $correctas / $total'),
                const SizedBox(height: 8),
                Text('Inicio:   $started'),
                Text('Término: $finished'),
                const Spacer(),
                Align(
                  alignment: Alignment.bottomRight,
                  child: OutlinedButton(
                    onPressed: ()=> Navigator.pop(context),
                    child: const Text('Volver'),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
