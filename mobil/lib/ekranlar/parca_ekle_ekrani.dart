import 'package:flutter/material.dart';

import '../api_servisi.dart';
import '../modeller.dart';
import '../ortak.dart';

class ParcaEkleEkrani extends StatefulWidget {
  const ParcaEkleEkrani({super.key});

  @override
  State<ParcaEkleEkrani> createState() => _ParcaEkleEkraniState();
}

class _ParcaEkleEkraniState extends State<ParcaEkleEkrani> {
  final _form = GlobalKey<FormState>();
  final _adGirisi = TextEditingController();
  final _renkGirisi = TextEditingController();

  GiyimTuru? _tur; // Tür zorunlu, varsayılanı yok
  Mevsim _mevsim = Mevsim.hepsi;
  Ortam _ortam = Ortam.gunluk;
  bool _turEksik = false;
  bool _kaydediliyor = false;

  @override
  void dispose() {
    _adGirisi.dispose();
    _renkGirisi.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    final formTamam = _form.currentState!.validate();
    setState(() => _turEksik = _tur == null);
    if (!formTamam || _tur == null) return;

    setState(() => _kaydediliyor = true);
    try {
      await ApiServisi.parcaEkle(
        ad: _adGirisi.text.trim(),
        tur: _tur!,
        renk: _renkGirisi.text.trim(),
        mevsim: _mevsim,
        ortam: _ortam,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true); // Dolabım ekranı listeyi yeniler
    } catch (e) {
      if (!mounted) return;
      setState(() => _kaydediliyor = false);
      mesajGoster(context, hataMesaji(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final renkler = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Yeni parça')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _adGirisi,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Parça adı',
                hintText: 'örn. Beyaz gömlek',
                border: OutlineInputBorder(),
              ),
              validator: (deger) =>
                  (deger == null || deger.trim().isEmpty) ? 'Parçanın adını yaz' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _renkGirisi,
              maxLength: 30,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Renk',
                hintText: 'örn. Beyaz',
                border: OutlineInputBorder(),
              ),
              validator: (deger) =>
                  (deger == null || deger.trim().isEmpty) ? 'Rengini yaz' : null,
            ),
            const BolumBasligi('Tür'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tur in GiyimTuru.values)
                  ChoiceChip(
                    avatar: Icon(turIkonu(tur), size: 18),
                    label: Text(tur.metin),
                    selected: _tur == tur,
                    onSelected: (_) => setState(() {
                      _tur = tur;
                      _turEksik = false;
                    }),
                  ),
              ],
            ),
            if (_turEksik)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Bir tür seç', style: TextStyle(color: renkler.error)),
              ),
            const BolumBasligi('Mevsim'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mevsim in Mevsim.values)
                  ChoiceChip(
                    label: Text(mevsim.metin),
                    selected: _mevsim == mevsim,
                    onSelected: (_) => setState(() => _mevsim = mevsim),
                  ),
              ],
            ),
            const BolumBasligi('Nerede giyersin?'),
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
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _kaydediliyor ? null : _kaydet,
              child: _kaydediliyor
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
