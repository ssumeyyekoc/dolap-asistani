using DolapApi.Models;

namespace DolapApi.Services;

// Kombin kuralları burada. Mobil uygulama sadece sonucu gösterir.
public static class KombinServisi
{
    // Sıcaklığa göre mevsim: 12'nin altı kış, 12-22 geçiş, 22'nin üstü yaz
    public static Mevsim MevsimBul(int sicaklik) =>
        sicaklik < 12 ? Mevsim.Kis :
        sicaklik <= 22 ? Mevsim.Gecis :
        Mevsim.Yaz;

    public static KombinOnerisi Oner(List<Parca> parcalar, int sicaklik, Ortam ortam)
    {
        var rnd = new Random();
        var mevsim = MevsimBul(sicaklik);

        // Hem ortama hem mevsime uyan parçalar
        var uygun = parcalar
            .Where(p => p.Ortam == ortam &&
                        (p.Mevsim == Mevsim.Hepsi || p.Mevsim == mevsim))
            .ToList();

        var secilen = new List<Parca>();
        var eksikler = new List<string>();

        var elbise = Sec(uygun, GiyimTuru.Elbise, rnd);
        var ust = Sec(uygun, GiyimTuru.Ust, rnd);
        var alt = Sec(uygun, GiyimTuru.Alt, rnd);

        // Elbise varsa ve üst-alt eksikse ya da yazı tura tutarsa elbise seçilir
        if (elbise != null && (ust == null || alt == null || rnd.Next(2) == 0))
        {
            secilen.Add(elbise);
        }
        else
        {
            if (ust != null) secilen.Add(ust); else eksikler.Add("Üst parça");
            if (alt != null) secilen.Add(alt); else eksikler.Add("Alt parça");
        }

        // 15 derecenin altında dış giyim aranır
        if (sicaklik < 15)
        {
            var dis = Sec(uygun, GiyimTuru.Dis, rnd);
            if (dis != null) secilen.Add(dis); else eksikler.Add("Dış giyim (hava soğuk)");
        }

        var ayakkabi = Sec(uygun, GiyimTuru.Ayakkabi, rnd);
        if (ayakkabi != null) secilen.Add(ayakkabi); else eksikler.Add("Ayakkabı");

        return new KombinOnerisi(secilen, eksikler);
    }

    private static Parca? Sec(List<Parca> liste, GiyimTuru tur, Random rnd)
    {
        var adaylar = liste.Where(p => p.Tur == tur).ToList();
        return adaylar.Count == 0 ? null : adaylar[rnd.Next(adaylar.Count)];
    }
}
