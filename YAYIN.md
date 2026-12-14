# API'yi internette yayınlama (Render, ücretsiz)

Depodaki `Dockerfile` ve `render.yaml` bu iş için hazır.

1. https://render.com adresine **GitHub ile** giriş yap.
2. **New +** > **Blueprint** seç, `dolap-asistani` deposunu bağla.
3. `render.yaml` otomatik okunur, **Apply** de. İlk kurulum birkaç dakika sürer.
4. Bitince Render sana `https://sanal-dolabim-api.onrender.com` gibi bir adres verir.
   Tarayıcıda açınca "Sanal Dolabım API çalışıyor" yazmalı.
5. Bu adresi iki yere yaz:
   - Haftalık takip formundaki **API adresi** satırına
   - `mobil/lib/api_servisi.dart` içindeki `canliAdres` satırına

## Bilmen gerekenler
- Ücretsiz planda API 15 dakika kullanılmazsa uyur, ilk istek 30-60 saniye gecikebilir. Sunumdan önce adresi bir kez aç.
- Ücretsiz planda disk kalıcı değildir; API uyuduğunda, yeniden başladığında veya yeniden
  yüklendiğinde SQLite verileri sıfırlanır. Kalıcı veri için PostgreSQL'e geçmek gerekir.
- Canlı adres `https` olduğu için Play Store sürümünde ek bir bağlantı izni gerekmez
  (`http` izni sadece geliştirme sürümünde açık).
