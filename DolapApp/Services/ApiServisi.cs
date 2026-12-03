using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using DolapApp.Models;

namespace DolapApp.Services;

// Sunucuyla konuşan tek yer burası. Adres değişirse sadece Adres satırını düzelt.
public static class ApiServisi
{
    // Android emülatöründe bilgisayarın localhost'u 10.0.2.2'dir.
    // Gerçek telefonda bilgisayarın IP adresini yaz (örn. http://192.168.1.20:5000).
    // API internette yayınlandığında adresi buraya yaz (örn. https://dolap-asistani-api.onrender.com).
    // Boş bırakılırsa bilgisayardaki yerel API kullanılır.
    private const string CanliAdres = "";

    private static string Adres =>
        !string.IsNullOrEmpty(CanliAdres)
            ? CanliAdres.TrimEnd('/')
            : DeviceInfo.Platform == DevicePlatform.Android
                ? "http://10.0.2.2:5000"
                : "http://localhost:5000";

    private static readonly JsonSerializerOptions secenek = new(JsonSerializerDefaults.Web)
    {
        Converters = { new JsonStringEnumConverter() }
    };

    private static readonly HttpClient http = new() { Timeout = TimeSpan.FromSeconds(10) };

    private static string Yol(string kisim) => $"{Adres}/{kisim}";

    public static async Task<List<Parca>> ParcalariGetir() =>
        await http.GetFromJsonAsync<List<Parca>>(Yol("api/parcalar"), secenek) ?? new();

    public static async Task<bool> ParcaEkle(ParcaIstek istek)
    {
        var cevap = await http.PostAsJsonAsync(Yol("api/parcalar"), istek, secenek);
        return cevap.IsSuccessStatusCode;
    }

    public static async Task<bool> ParcaSil(int id)
    {
        var cevap = await http.DeleteAsync(Yol($"api/parcalar/{id}"));
        return cevap.IsSuccessStatusCode;
    }

    public static async Task<KombinOnerisi> KombinOner(int sicaklik, Ortam ortam) =>
        await http.GetFromJsonAsync<KombinOnerisi>(
            Yol($"api/kombin/oner?sicaklik={sicaklik}&ortam={ortam}"), secenek) ?? new();

    public static async Task<bool> KombinKaydet(string ad, List<int> parcaIdleri)
    {
        var cevap = await http.PostAsJsonAsync(Yol("api/kombinler"), new KombinIstek(ad, parcaIdleri), secenek);
        return cevap.IsSuccessStatusCode;
    }

    public static async Task<List<KayitliKombin>> KombinleriGetir() =>
        await http.GetFromJsonAsync<List<KayitliKombin>>(Yol("api/kombinler"), secenek) ?? new();

    public static async Task<bool> KombinSil(int id)
    {
        var cevap = await http.DeleteAsync(Yol($"api/kombinler/{id}"));
        return cevap.IsSuccessStatusCode;
    }
}
