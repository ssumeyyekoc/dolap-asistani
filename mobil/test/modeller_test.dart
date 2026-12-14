import 'package:flutter_test/flutter_test.dart';
import 'package:sanal_dolabim/modeller.dart';

// Çalıştırmak için: cd mobil && flutter test
void main() {
  test("Parça API'nin gönderdiği JSON'dan okunur", () {
    final parca = Parca.fromJson({
      'id': 3,
      'ad': 'Beyaz gömlek',
      'tur': 'Ust',
      'renk': 'Beyaz',
      'mevsim': 'Hepsi',
      'ortam': 'Gunluk',
      'eklenmeTarihi': '2026-12-03T13:49:05.1234567',
    });

    expect(parca.tur, GiyimTuru.ust);
    expect(parca.ozet, 'Üst · Beyaz · Her mevsim · Günlük');
  });

  test('Kombin önerisi eksik parçalarla birlikte okunur', () {
    final oneri = KombinOnerisi.fromJson({
      'parcalar': [
        {'id': 1, 'ad': 'Kot', 'tur': 'Alt', 'renk': 'Mavi', 'mevsim': 'Kis', 'ortam': 'Spor'},
      ],
      'eksikler': ['Üst parça', 'Ayakkabı'],
    });

    expect(oneri.parcalar.single.mevsim, Mevsim.kis);
    expect(oneri.parcalar.single.ortam, Ortam.spor);
    expect(oneri.eksikler, ['Üst parça', 'Ayakkabı']);
  });

  test('Saat dilimi yazmayan tarih UTC kabul edilir', () {
    final kombin = KayitliKombin.fromJson({
      'id': 1,
      'ad': 'Ofis',
      'tarih': '2026-12-03T13:49:05.1234567',
      'parcalar': [],
    });

    expect(kombin.tarih.isUtc, isTrue);
    expect(kombin.tarih.hour, 13);
    expect(kombin.parcalarMetni, 'Parçaları dolaptan silinmiş');
  });

  test('Bilinmeyen tür değeri hata verir', () {
    expect(() => GiyimTuru.apidan('Sapka'), throwsStateError);
  });
}
