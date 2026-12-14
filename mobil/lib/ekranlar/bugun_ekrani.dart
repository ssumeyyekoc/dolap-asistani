import 'package:flutter/material.dart';

import '../api_servisi.dart';
import '../modeller.dart';
import '../ortak.dart';

class BugunEkrani extends StatefulWidget {
  const BugunEkrani({super.key});

  @override
  State<BugunEkrani> createState() => _BugunEkraniState();
}

class _BugunEkraniState extends State<BugunEkrani> {
  final _sicaklikGirisi = TextEditingController();
  Ortam _ortam = Ortam.gunluk;
  KombinOnerisi? _oneri;
  bool _bekleniyor = false;

  @override
  void dispose() {
    _sicaklikGirisi.dispose();
    super.dispose();
  }

  Future<void> _oner() async {
    FocusScope.of(context).unfocus();

    final sicaklik = int.tryParse(_sicaklikGirisi.text.trim());
    if (sicaklik == null || sicaklik < -30 || sicaklik > 50) {
      mesajGoster(context, 'Sıcaklık için -30 ile 50 arasında bir sayı yaz.');
      return;
    }

    setState(() => _bekleniyor = true);
    try {
      final oneri = await ApiServisi.kombinOner(sicaklik, _ortam);
      if (!mounted) return;
      setState(() {
        _oneri = oneri;
        _bekleniyor = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _bekleniyor = false);
      mesajGoster(context, hataMesaji(e));
    }
  }

  Future<void> _kaydet() async {
    final oneri = _oneri;
    if (oneri == null || oneri.parcalar.isEmpty) return;

    final ad = await _adSor();
    if (ad == null || ad.isEmpty || !mounted) return;

    try {
      await ApiServisi.kombinKaydet(ad, oneri.parcalar.map((p) => p.id).toList());
      if (!mounted) return;
      mesajGoster(context, 'Kombin Kaydettiklerim sekmesine eklendi.');
    } catch (e) {
      if (!mounted) return;
      mesajGoster(context, hataMesaji(e));
    }
  }

  // Kombine ad sorar. Vazgeçilirse null döner.
  Future<String?> _adSor() {
    var yazilan = '';
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kombini kaydet'),
        content: TextField(
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Kombine bir ad ver'),
          onChanged: (deger) => yazilan = deger,
          onSubmitted: (deger) => Navigator.pop(context, deger.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, yazilan.trim()),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oneri = _oneri;

    return Scaffold(
      appBar: AppBar(title: const Text('Bugün ne giysem?')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _sicaklikGirisi,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            decoration: const InputDecoration(
              labelText: 'Hava sıcaklığı',
              suffixText: '°C',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _oner(),
          ),
          const BolumBasligi('Nereye gidiyorsun?'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final ortam in Ortam.values)
                ChoiceChip(
                  label: Text(ortam.metin),
                  selected: _ortam == ortam,
                  onSelected: (_) => setState(() => _ortam = ortam),
                ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _bekleniyor ? null : _oner,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Kombin öner'),
          ),
          if (_bekleniyor)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (!_bekleniyor && oneri != null) ..._sonuc(oneri),
        ],
      ),
    );
  }

  List<Widget> _sonuc(KombinOnerisi oneri) {
    final renkler = Theme.of(context).colorScheme;

    return [
      const SizedBox(height: 24),
      if (oneri.eksikler.isNotEmpty)
        Card(
          color: renkler.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              'Dolabında eksik: ${oneri.eksikler.join(', ')}',
              style: TextStyle(color: renkler.onErrorContainer),
            ),
          ),
        ),
      for (final parca in oneri.parcalar)
        Card(
          child: ListTile(
            leading: CircleAvatar(child: Icon(turIkonu(parca.tur))),
            title: Text(parca.ad, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(parca.ozet),
          ),
        ),
      if (oneri.parcalar.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: OutlinedButton.icon(
            onPressed: _kaydet,
            icon: const Icon(Icons.favorite_border),
            label: const Text('Bu kombini kaydet'),
          ),
        ),
    ];
  }
}
