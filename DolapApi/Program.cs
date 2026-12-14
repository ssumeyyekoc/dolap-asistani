using System.Text.Json.Serialization;
using DolapApi.Data;
using DolapApi.Models;
using DolapApi.Services;
using Microsoft.EntityFrameworkCore;
using Npgsql;

var builder = WebApplication.CreateBuilder(args);

// Yayın ortamı (Render vb.) portu PORT değişkeniyle verir
var port = Environment.GetEnvironmentVariable("PORT");
if (!string.IsNullOrEmpty(port))
    builder.WebHost.UseUrls($"http://0.0.0.0:{port}");

// Veritabanı: internette (Render) PostgreSQL, bilgisayarda tek dosyalık SQLite.
// Render, PostgreSQL adresini DATABASE_URL değişkeniyle verir.
var veritabaniAdresi = Environment.GetEnvironmentVariable("DATABASE_URL");
if (!string.IsNullOrEmpty(veritabaniAdresi))
    builder.Services.AddDbContext<DolapContext>(o => o.UseNpgsql(PostgresBaglantisi(veritabaniAdresi)));
else
    builder.Services.AddDbContext<DolapContext>(o => o.UseSqlite("Data Source=dolap.db"));

// Enum değerleri JSON'da sayı yerine yazı olarak gelsin ve gitsin ("Ust", "Gunluk")
builder.Services.ConfigureHttpJsonOptions(o =>
    o.SerializerOptions.Converters.Add(new JsonStringEnumConverter()));

var app = builder.Build();

// Veritabanı yoksa oluştur
using (var scope = app.Services.CreateScope())
{
    scope.ServiceProvider.GetRequiredService<DolapContext>().Database.EnsureCreated();
}

app.MapGet("/", () => "Sanal Dolabım API çalışıyor");

// ---------- Parçalar ----------

app.MapGet("/api/parcalar", async (DolapContext db) =>
    await db.Parcalar.OrderByDescending(p => p.Id).ToListAsync());

app.MapPost("/api/parcalar", async (ParcaIstek istek, DolapContext db) =>
{
    if (string.IsNullOrWhiteSpace(istek.Ad) || string.IsNullOrWhiteSpace(istek.Renk))
        return Results.BadRequest(new { hata = "Ad ve renk zorunludur." });

    if (!Enum.IsDefined(istek.Tur) || !Enum.IsDefined(istek.Mevsim) || !Enum.IsDefined(istek.Ortam))
        return Results.BadRequest(new { hata = "Tür, mevsim veya ortam geçersiz." });

    var parca = new Parca
    {
        Ad = istek.Ad.Trim(),
        Tur = istek.Tur,
        Renk = istek.Renk.Trim(),
        Mevsim = istek.Mevsim,
        Ortam = istek.Ortam
    };

    db.Parcalar.Add(parca);
    await db.SaveChangesAsync();
    return Results.Created($"/api/parcalar/{parca.Id}", parca);
});

app.MapDelete("/api/parcalar/{id:int}", async (int id, DolapContext db) =>
{
    var parca = await db.Parcalar.FindAsync(id);
    if (parca is null)
        return Results.NotFound(new { hata = "Parça bulunamadı." });

    db.Parcalar.Remove(parca);
    await db.SaveChangesAsync();
    return Results.NoContent();
});

// ---------- Kombin önerisi ----------
// Örnek: /api/kombin/oner?sicaklik=10&ortam=Gunluk
app.MapGet("/api/kombin/oner", async (int sicaklik, string ortam, DolapContext db) =>
{
    if (!Enum.TryParse<Ortam>(ortam, true, out var ortamDegeri) || !Enum.IsDefined(ortamDegeri))
        return Results.BadRequest(new { hata = "Ortam: Gunluk, Resmi veya Spor olmalı." });

    var parcalar = await db.Parcalar.ToListAsync();
    return Results.Ok(KombinServisi.Oner(parcalar, sicaklik, ortamDegeri));
});

// ---------- Kayıtlı kombinler ----------

app.MapGet("/api/kombinler", async (DolapContext db) =>
{
    var kombinler = await db.Kombinler.OrderByDescending(k => k.Id).ToListAsync();
    var parcalar = await db.Parcalar.ToDictionaryAsync(p => p.Id);

    return kombinler.Select(k => new
    {
        k.Id,
        k.Ad,
        k.Tarih,
        Parcalar = k.ParcaIdleri
            .Split(',', StringSplitOptions.RemoveEmptyEntries)
            .Select(s => int.Parse(s))
            .Where(id => parcalar.ContainsKey(id))
            .Select(id => parcalar[id])
            .ToList()
    });
});

app.MapPost("/api/kombinler", async (KombinIstek istek, DolapContext db) =>
{
    if (string.IsNullOrWhiteSpace(istek.Ad) || istek.ParcaIdleri == null || istek.ParcaIdleri.Count == 0)
        return Results.BadRequest(new { hata = "Kombin adı ve en az bir parça gerekli." });

    var idler = istek.ParcaIdleri.Distinct().ToList();
    var varOlanSayisi = await db.Parcalar.CountAsync(p => idler.Contains(p.Id));
    if (varOlanSayisi != idler.Count)
        return Results.BadRequest(new { hata = "Parçalardan biri dolapta yok." });

    var kombin = new KayitliKombin
    {
        Ad = istek.Ad.Trim(),
        ParcaIdleri = string.Join(",", idler)
    };

    db.Kombinler.Add(kombin);
    await db.SaveChangesAsync();
    return Results.Created($"/api/kombinler/{kombin.Id}", new { kombin.Id, kombin.Ad, kombin.Tarih });
});

app.MapDelete("/api/kombinler/{id:int}", async (int id, DolapContext db) =>
{
    var kombin = await db.Kombinler.FindAsync(id);
    if (kombin is null)
        return Results.NotFound(new { hata = "Kombin bulunamadı." });

    db.Kombinler.Remove(kombin);
    await db.SaveChangesAsync();
    return Results.NoContent();
});

app.Run();

// Render adresi "postgresql://kullanici:sifre@sunucu:port/veritabani" biçiminde verir,
// Npgsql ise "Host=...;Username=..." biçimini ister. Bu fonksiyon çevirir.
static string PostgresBaglantisi(string adres)
{
    if (!adres.StartsWith("postgres://") && !adres.StartsWith("postgresql://"))
        return adres; // Zaten Npgsql biçimindeyse olduğu gibi kullan

    var uri = new Uri(adres);
    var kullanici = uri.UserInfo.Split(':', 2);
    var baglanti = new NpgsqlConnectionStringBuilder
    {
        Host = uri.Host,
        Port = uri.Port > 0 ? uri.Port : 5432,
        Username = Uri.UnescapeDataString(kullanici[0]),
        Password = kullanici.Length > 1 ? Uri.UnescapeDataString(kullanici[1]) : "",
        Database = uri.AbsolutePath.TrimStart('/')
    };
    return baglanti.ConnectionString;
}
