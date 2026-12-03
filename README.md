# Dolap Asistanı

Kullanıcının dolabındaki kıyafetleri kaydettiği ve hava sıcaklığı ile ortama (günlük, resmi, spor) göre dolabındaki parçalardan kombin önerisi aldığı mobil uygulama.

- **Mobil:** .NET MAUI (`DolapApp/`)
- **Arka yüz (API):** ASP.NET Core Web API + SQLite (`DolapApi/`)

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
Mobil: `DolapApp/OKU.txt` içindeki kurulum adımlarını izle (`DolapApp` klasörü, yeni bir .NET MAUI projesine kopyalanacak dosyaları içerir).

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
- Google Play kapalı test

## Mobil projeyi kurma (Mac)
`bash mobil-kur.sh` komutu boş bir MAUI projesi üretip ekranları üstüne koyar. Önce `sudo dotnet workload install maui` gerekir.
