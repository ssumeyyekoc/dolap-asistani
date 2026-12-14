import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'modeller.dart';

// Sunucuyla konuşan tek yer burası. Adres değişirse sadece canliAdres satırını düzelt.
class ApiServisi {
  // API internette yayınlandığında adresini buraya yaz
  // (örn. https://sanal-dolabim-api.onrender.com).
  // Boş bırakılırsa bilgisayardaki yerel API kullanılır.
  static const String canliAdres = '';

  // Android emülatörü bilgisayarın localhost'una 10.0.2.2 adresiyle ulaşır.
  // Gerçek telefonda bilgisayarın IP adresini canliAdres'e yaz (örn. http://192.168.1.20:5000).
  static String get adres {
    if (canliAdres.isNotEmpty) return canliAdres.replaceAll(RegExp(r'/+$'), '');
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }

  // Ücretsiz sunucu uykudan uyanırken ilk istek bir dakikaya yakın sürebilir
  static const Duration _sure = Duration(seconds: 60);
  static const Map<String, String> _jsonBasligi = {'Content-Type': 'application/json'};

  static Uri _yol(String kisim, [Map<String, String>? sorgu]) =>
      Uri.parse('$adres/$kisim').replace(queryParameters: sorgu);

  // ---------- Parçalar ----------

  static Future<List<Parca>> parcalariGetir() async {
    final cevap = await http.get(_yol('api/parcalar')).timeout(_sure);
    _kontrolEt(cevap);
    return (_govde(cevap) as List)
        .map((p) => Parca.fromJson(p as Map<String, dynamic>))
        .toList();
  }

  static Future<void> parcaEkle({
    required String ad,
    required GiyimTuru tur,
    required String renk,
    required Mevsim mevsim,
    required Ortam ortam,
  }) async {
    final cevap = await http
        .post(
          _yol('api/parcalar'),
          headers: _jsonBasligi,
          body: jsonEncode({
            'ad': ad,
            'tur': tur.apiAdi,
            'renk': renk,
            'mevsim': mevsim.apiAdi,
            'ortam': ortam.apiAdi,
          }),
        )
        .timeout(_sure);
    _kontrolEt(cevap);
  }

  static Future<void> parcaSil(int id) async {
    final cevap = await http.delete(_yol('api/parcalar/$id')).timeout(_sure);
    _kontrolEt(cevap);
  }

  // ---------- Kombin önerisi ----------

  static Future<KombinOnerisi> kombinOner(int sicaklik, Ortam ortam) async {
    final cevap = await http
        .get(_yol('api/kombin/oner', {
          'sicaklik': '$sicaklik',
          'ortam': ortam.apiAdi,
        }))
        .timeout(_sure);
    _kontrolEt(cevap);
    return KombinOnerisi.fromJson(_govde(cevap) as Map<String, dynamic>);
  }

  // ---------- Kayıtlı kombinler ----------

  static Future<List<KayitliKombin>> kombinleriGetir() async {
    final cevap = await http.get(_yol('api/kombinler')).timeout(_sure);
    _kontrolEt(cevap);
    return (_govde(cevap) as List)
        .map((k) => KayitliKombin.fromJson(k as Map<String, dynamic>))
        .toList();
  }

  static Future<void> kombinKaydet(String ad, List<int> parcaIdleri) async {
    final cevap = await http
        .post(
          _yol('api/kombinler'),
          headers: _jsonBasligi,
          body: jsonEncode({'ad': ad, 'parcaIdleri': parcaIdleri}),
        )
        .timeout(_sure);
    _kontrolEt(cevap);
  }

  static Future<void> kombinSil(int id) async {
    final cevap = await http.delete(_yol('api/kombinler/$id')).timeout(_sure);
    _kontrolEt(cevap);
  }

  // ---------- Yardımcılar ----------

  // Türkçe karakterler bozulmasın diye gövde her zaman UTF-8 okunur
  static dynamic _govde(http.Response cevap) =>
      jsonDecode(utf8.decode(cevap.bodyBytes));

  // Başarısız cevapta API'nin {"hata": "..."} mesajını kullanıcıya göstermek için fırlatır
  static void _kontrolEt(http.Response cevap) {
    if (cevap.statusCode >= 200 && cevap.statusCode < 300) return;

    var mesaj = 'Sunucu hatası (${cevap.statusCode}).';
    try {
      final govde = _govde(cevap);
      if (govde is Map && govde['hata'] is String) mesaj = govde['hata'] as String;
    } catch (_) {
      // Gövde JSON değilse varsayılan mesaj kalır
    }
    throw ApiHatasi(mesaj);
  }
}

class ApiHatasi implements Exception {
  ApiHatasi(this.mesaj);

  final String mesaj;

  @override
  String toString() => mesaj;
}

// Ekranlarda gösterilecek hata yazısı
String hataMesaji(Object hata) => hata is ApiHatasi
    ? hata.mesaj
    : 'Sunucuya ulaşılamadı. API çalışıyor mu, internet bağlantın var mı?';
