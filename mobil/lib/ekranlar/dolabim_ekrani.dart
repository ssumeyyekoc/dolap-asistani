import 'package:flutter/material.dart';

import '../api_servisi.dart';
import '../modeller.dart';
import '../ortak.dart';
import 'parca_ekle_ekrani.dart';

class DolabimEkrani extends StatefulWidget {
  const DolabimEkrani({super.key});

  @override
  State<DolabimEkrani> createState() => _DolabimEkraniState();
}

class _DolabimEkraniState extends State<DolabimEkrani> {
  List<Parca> _parcalar = [];
  bool _yukleniyor = true;
  String? _hata;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    try {
      final parcalar = await ApiServisi.parcalariGetir();
      if (!mounted) return;
      setState(() {
        _parcalar = parcalar;
        _hata = null;
        _yukleniyor = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hata = hataMesaji(e);
        _yukleniyor = false;
      });
    }
  }

  void _tekrarDene() {
    setState(() => _yukleniyor = true);
    _yukle();
  }

  Future<void> _ekle() async {
    final eklendi = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ParcaEkleEkrani()),
    );
    if (eklendi == true) await _yukle();
  }

  Future<void> _sil(Parca parca) async {
    final onay = await silmeOnayi(context, '"${parca.ad}" dolaptan silinsin mi?');
    if (!onay) return;

    try {
      await ApiServisi.parcaSil(parca.id);
    } catch (e) {
      if (mounted) mesajGoster(context, hataMesaji(e));
    }
    await _yukle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dolabım')),
      body: _govde(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ekle,
        icon: const Icon(Icons.add),
        label: const Text('Parça ekle'),
      ),
    );
  }

  Widget _govde() {
    if (_yukleniyor) return const Center(child: CircularProgressIndicator());
    if (_hata != null) return HataGorunumu(mesaj: _hata!, tekrarDene: _tekrarDene);
    if (_parcalar.isEmpty) {
      return const BosGorunum(
        mesaj: 'Dolabın boş.\nİlk parçanı eklemek için aşağıdaki düğmeye bas.',
        ikon: Icons.checkroom,
      );
    }

    return RefreshIndicator(
      onRefresh: _yukle,
      child: ListView.separated(
        // Alttaki "Parça ekle" düğmesi son parçayı kapatmasın
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        itemCount: _parcalar.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final parca = _parcalar[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Icon(turIkonu(parca.tur))),
              title: Text(parca.ad, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(parca.ozet),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Sil',
                onPressed: () => _sil(parca),
              ),
            ),
          );
        },
      ),
    );
  }
}
