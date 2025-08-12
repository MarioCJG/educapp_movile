import 'package:flutter/material.dart';
import 'actividades_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EduPlay - Inicio')),
      body: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 16,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.extension),
              label: const Text('Actividades'),
              onPressed: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const ActividadesPage())),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.emoji_events),
              label: const Text('Mis Puntos'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pronto 🤓'))
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
