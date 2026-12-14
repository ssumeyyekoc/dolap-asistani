import 'package:flutter/material.dart';

import 'modeller.dart';

// Birden çok ekranda kullanılan küçük parçalar

IconData turIkonu(GiyimTuru tur) => switch (tur) {
      GiyimTuru.ust => Icons.checkroom,
      GiyimTuru.alt => Icons.layers,
      GiyimTuru.elbise => Icons.woman,
      GiyimTuru.dis => Icons.ac_unit,
      GiyimTuru.ayakkabi => Icons.directions_walk,
    };

void mesajGoster(BuildContext context, String mesaj) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mesaj)));
}

// "Sil / Vazgeç" sorusu. Kullanıcı Sil'e basarsa true döner.
Future<bool> silmeOnayi(BuildContext context, String mesaj) async {
  final sonuc = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Silinsin mi?'),
      content: Text(mesaj),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Sil'),
        ),
      ],
    ),
  );
  return sonuc ?? false;
}

class HataGorunumu extends StatelessWidget {
  const HataGorunumu({super.key, required this.mesaj, required this.tekrarDene});

  final String mesaj;
  final VoidCallback tekrarDene;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(mesaj, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: tekrarDene, child: const Text('Tekrar dene')),
          ],
        ),
      ),
    );
  }
}

class BosGorunum extends StatelessWidget {
  const BosGorunum({super.key, required this.mesaj, required this.ikon});

  final String mesaj;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(mesaj, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class BolumBasligi extends StatelessWidget {
  const BolumBasligi(this.metin, {super.key});

  final String metin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(metin, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
