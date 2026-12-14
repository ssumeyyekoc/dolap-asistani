# Sanal Dolabım

Kullanıcının dolabındaki kıyafetleri kaydettiği ve hava sıcaklığı ile ortama (günlük, resmi, spor) göre dolabındaki parçalardan kombin önerisi aldığı mobil uygulama.

- **Mobil:** Flutter (`mobil/`)
- **Arka yüz (API):** ASP.NET Core Web API + PostgreSQL (internette) / SQLite (bilgisayarda) (`DolapApi/`)

## Özellikler (sürüm 1)
- Dolaba parça ekleme, listeleme, silme
- Sıcaklık ve ortama göre kombin önerisi; eksik parça varsa uyarı
- Beğenilen kombini kaydetme ve silme

## Çalıştırma
API:
```
cd DolapApi
dotnet run --urls http://localhost:5000
```
Mobil (ilk seferde bir kez, Flutter kurulu olmalı):
```
bash mobil/kur.sh
```
Sonra her seferinde, API çalışırken:
```
cd mobil
flutter run
```
Android emülatörü bilgisayardaki API'ye `10.0.2.2` adresiyle, iOS simülatörü `localhost` ile ulaşır. Uygulama bunu kendisi seçer. API internete yüklenince adresi `mobil/lib/api_servisi.dart` içindeki `canliAdres` satırına yaz.

Testler: `cd mobil && flutter test`

## Mobil kod düzeni
| Dosya | Ne var |
|---|---|
| `lib/main.dart` | Uygulama ve alttaki üç sekme |
| `lib/modeller.dart` | Parça, kombin önerisi, kayıtlı kombin |
| `lib/api_servisi.dart` | API ile konuşan tek yer |
| `lib/ortak.dart` | Ortak parçalar (silme sorusu, hata ve boş görünümleri) |
| `lib/ekranlar/` | Dolabım, Parça Ekle, Bugün, Kaydettiklerim ekranları |

## Yayınlama
Bkz. [YAYIN.md](YAYIN.md) (Render üzerinde ücretsiz).

## API uç noktaları
| Yöntem | Adres | Ne yapar |
|---|---|---|
| GET | `/api/parcalar` | Dolabı listeler |
| POST | `/api/parcalar` | Parça ekler |
| DELETE | `/api/parcalar/{id}` | Parça siler |
| GET | `/api/kombin/oner?sicaklik=10&ortam=Gunluk` | Kombin önerir |
| GET | `/api/kombinler` | Kayıtlı kombinler |
| POST | `/api/kombinler` | Kombini kaydeder |
| DELETE | `/api/kombinler/{id}` | Kombini siler |

## Yapılacaklar
- Kullanıcı girişi
- Gerçek hava durumu servisi
- Google Play'de yayın
