import 'package:flutter/material.dart';

import '../api_servisi.dart';
import '../modeller.dart';
import '../ortak.dart';

class KaydettiklerimEkrani extends StatefulWidget {
  const KaydettiklerimEkrani({super.key});

  @override
  State<KaydettiklerimEkrani> createState() => _KaydettiklerimEkraniState();
}

class _KaydettiklerimEkraniState extends State<KaydettiklerimEkrani> {
  List<KayitliKombin> _kombinler = [];
  bool _yukleniyor = true;
  String? _hata;

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  Future<void> _yukle() async {
    try {
      final kombinler = await ApiServisi.kombinleriGetir();
      if (!mounted) return;
      setState(() {
        _kombinler = kombinler;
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

  Future<void> _sil(KayitliKombin kombin) async {
    final onay = await silmeOnayi(context, '"${kombin.ad}" silinsin mi?');
    if (!onay) return;

    try {
      await ApiServisi.kombinSil(kombin.id);
    } catch (e) {
      if (mounted) mesajGoster(context, hataMesaji(e));
    }
    await _yukle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kaydettiklerim')),
      body: _govde(),
    );
  }

  Widget _govde() {
    if (_yukleniyor) return const Center(child: CircularProgressIndicator());
    if (_hata != null) return HataGorunumu(mesaj: _hata!, tekrarDene: _tekrarDene);
    if (_kombinler.isEmpty) {
      return const BosGorunum(
        mesaj: 'Henüz kayıtlı kombinin yok.\nBugün sekmesinden bir kombin kaydedebilirsin.',
        ikon: Icons.favorite_border,
      );
    }

    return RefreshIndicator(
      onRefresh: _yukle,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _kombinler.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final kombin = _kombinler[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.favorite)),
              title: Text(kombin.ad, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${kombin.parcalarMetni}\n${kombin.tarihMetni}'),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Sil',
                onPressed: () => _sil(kombin),
              ),
            ),
          );
        },
      ),
    );
  }
}
