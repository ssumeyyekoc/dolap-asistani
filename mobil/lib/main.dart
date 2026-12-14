import 'package:flutter/material.dart';

import 'ekranlar/bugun_ekrani.dart';
import 'ekranlar/dolabim_ekrani.dart';
import 'ekranlar/kaydettiklerim_ekrani.dart';

void main() => runApp(const SanalDolabimApp());

class SanalDolabimApp extends StatelessWidget {
  const SanalDolabimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sanal Dolabım',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB5838D)),
      ),
      home: const AnaSayfa(),
    );
  }
}

// Alttaki üç sekme: Dolabım, Bugün, Kaydettiklerim
class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  int _secili = 0;

  @override
  Widget build(BuildContext context) {
    // Sekme her açıldığında sayfa yeniden kurulur, böylece listeler hep güncel gelir
    const sayfalar = [DolabimEkrani(), BugunEkrani(), KaydettiklerimEkrani()];

    return Scaffold(
      body: sayfalar[_secili],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _secili,
        onDestinationSelected: (i) => setState(() => _secili = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom),
            label: 'Dolabım',
          ),
          NavigationDestination(
            icon: Icon(Icons.wb_sunny_outlined),
            selectedIcon: Icon(Icons.wb_sunny),
            label: 'Bugün',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Kaydettiklerim',
          ),
        ],
      ),
    );
  }
}
