# API'yi internette yayınlama (Render, ücretsiz)

Depodaki `Dockerfile` ve `render.yaml` bu iş için hazır.

1. https://render.com adresine **GitHub ile** giriş yap.
2. **New +** > **Blueprint** seç, `dolap-asistani` deposunu bağla.
3. `render.yaml` otomatik okunur, **Apply** de. İlk kurulum birkaç dakika sürer.
4. Bitince Render sana `https://dolap-asistani-api.onrender.com` gibi bir adres verir.
   Tarayıcıda açınca "Dolap Asistanı API çalışıyor" yazmalı.
5. Bu adresi iki yere yaz:
   - Haftalık takip formundaki **API adresi** satırına
   - `DolapApp/Services/ApiServisi.cs` içindeki `CanliAdres` satırına

## Bilmen gerekenler
- Ücretsiz planda API 15 dakika kullanılmazsa uyur, ilk istek 30-60 saniye gecikebilir. Sunumdan önce adresi bir kez aç.
- Ücretsiz planda disk kalıcı değildir; API yeniden başlayınca SQLite verileri sıfırlanır.
  Ders teslimi için sorun değil, bitirme için gerçek bir veritabanına (PostgreSQL) geçeriz.
- Canlı adres `https` olduğu için Android'de `usesCleartextTraffic` ayarına artık gerek kalmaz.
