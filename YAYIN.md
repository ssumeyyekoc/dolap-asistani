# API'yi internette yayınlama (Render, ücretsiz)

Depodaki `Dockerfile` ve `render.yaml` bu iş için hazır. `render.yaml` iki şey kurar:
API (`sanal-dolabim-api`) ve verilerin kalıcı durduğu ücretsiz PostgreSQL veritabanı (`sanal-dolabim-db`).

1. https://render.com adresine **GitHub ile** giriş yap.
2. **New +** > **Blueprint** seç, `dolap-asistani` deposunu bağla.
3. `render.yaml` otomatik okunur, **Apply** de. İlk kurulum birkaç dakika sürer.
4. Bitince Render sana `https://sanal-dolabim-api.onrender.com` gibi bir adres verir.
   Tarayıcıda açınca "Sanal Dolabım API çalışıyor" yazmalı.
5. Bu adresi iki yere yaz:
   - Haftalık takip formundaki **API adresi** satırına
   - `mobil/lib/api_servisi.dart` içindeki `canliAdres` satırına

## Bilmen gerekenler
- Ücretsiz planda API 15 dakika kullanılmazsa uyur, ilk istek bir dakikaya kadar gecikebilir.
  Sunumdan önce adresi bir kez aç.
- Veriler PostgreSQL'de durduğu için API uyuyunca veya yeniden başlayınca silinmez.
- Ücretsiz PostgreSQL oluşturulduktan 30 gün sonra sona erer; 14 gün içinde ücretli plana
  geçilmezse veriler silinir. Ders teslimi için yeterli.
- Bilgisayarda çalıştırırken `DATABASE_URL` olmadığı için API yine tek dosyalık SQLite kullanır.
- Canlı adres `https` olduğu için Play Store sürümünde ek bir bağlantı izni gerekmez
  (`http` izni sadece geliştirme sürümünde açık).
