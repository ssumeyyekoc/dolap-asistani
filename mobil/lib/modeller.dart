// API ile aynı değerler kullanılır. JSON'da yazı olarak gidip gelir ("Ust", "Gunluk" gibi).
// apiAdi: API'nin beklediği değer, metin: ekranda görünen yazı.

enum GiyimTuru {
  ust('Ust', 'Üst'),
  alt('Alt', 'Alt'),
  elbise('Elbise', 'Elbise'),
  dis('Dis', 'Dış giyim'),
  ayakkabi('Ayakkabi', 'Ayakkabı');

  const GiyimTuru(this.apiAdi, this.metin);
  final String apiAdi;
  final String metin;

  static GiyimTuru apidan(String deger) =>
      values.firstWhere((e) => e.apiAdi == deger);
}

enum Mevsim {
  hepsi('Hepsi', 'Her mevsim'),
  yaz('Yaz', 'Yaz'),
  gecis('Gecis', 'Geçiş'),
  kis('Kis', 'Kış');

  const Mevsim(this.apiAdi, this.metin);
  final String apiAdi;
  final String metin;

  static Mevsim apidan(String deger) =>
      values.firstWhere((e) => e.apiAdi == deger);
}

enum Ortam {
  gunluk('Gunluk', 'Günlük'),
  resmi('Resmi', 'Resmi'),
  spor('Spor', 'Spor');

  const Ortam(this.apiAdi, this.metin);
  final String apiAdi;
  final String metin;

  static Ortam apidan(String deger) =>
      values.firstWhere((e) => e.apiAdi == deger);
}

// Dolaptaki bir giyim parçası
class Parca {
  const Parca({
    required this.id,
    required this.ad,
    required this.tur,
    required this.renk,
    required this.mevsim,
    required this.ortam,
  });

  final int id;
  final String ad;
  final GiyimTuru tur;
  final String renk;
  final Mevsim mevsim;
  final Ortam ortam;

  factory Parca.fromJson(Map<String, dynamic> json) => Parca(
        id: json['id'] as int,
        ad: json['ad'] as String,
        tur: GiyimTuru.apidan(json['tur'] as String),
        renk: json['renk'] as String,
        mevsim: Mevsim.apidan(json['mevsim'] as String),
        ortam: Ortam.apidan(json['ortam'] as String),
      );

  String get ozet => '${tur.metin} · $renk · ${mevsim.metin} · ${ortam.metin}';
}

// API'nin kombin önerisi: seçilen parçalar ve dolapta eksik olanlar
class KombinOnerisi {
  const KombinOnerisi({required this.parcalar, required this.eksikler});

  final List<Parca> parcalar;
  final List<String> eksikler;

  factory KombinOnerisi.fromJson(Map<String, dynamic> json) => KombinOnerisi(
        parcalar: (json['parcalar'] as List)
            .map((p) => Parca.fromJson(p as Map<String, dynamic>))
            .toList(),
        eksikler: (json['eksikler'] as List).cast<String>(),
      );
}

// Kullanıcının beğenip kaydettiği kombin
class KayitliKombin {
  const KayitliKombin({
    required this.id,
    required this.ad,
    required this.tarih,
    required this.parcalar,
  });

  final int id;
  final String ad;
  final DateTime tarih;
  final List<Parca> parcalar;

  factory KayitliKombin.fromJson(Map<String, dynamic> json) => KayitliKombin(
        id: json['id'] as int,
        ad: json['ad'] as String,
        tarih: utcOlarakOku(json['tarih'] as String),
        parcalar: (json['parcalar'] as List)
            .map((p) => Parca.fromJson(p as Map<String, dynamic>))
            .toList(),
      );

  String get parcalarMetni => parcalar.isEmpty
      ? 'Parçaları dolaptan silinmiş'
      : parcalar.map((p) => p.ad).join(', ');

  String get tarihMetni {
    final t = tarih.toLocal();
    String iki(int sayi) => sayi.toString().padLeft(2, '0');
    return '${iki(t.day)}.${iki(t.month)}.${t.year} ${iki(t.hour)}:${iki(t.minute)}';
  }
}

// API tarihleri UTC olarak saklar, ama veritabanından okununca sonunda "Z" olmadan gelebilir.
// Saat dilimi yazmıyorsa UTC kabul edilir, ekranda yerel saate çevrilir.
DateTime utcOlarakOku(String metin) {
  final saatDilimiVar =
      metin.endsWith('Z') || RegExp(r'[+-]\d{2}:\d{2}$').hasMatch(metin);
  return DateTime.parse(saatDilimiVar ? metin : '${metin}Z');
}
