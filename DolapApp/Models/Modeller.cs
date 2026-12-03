namespace DolapApp.Models;

// Sıra, API'deki enum sırasıyla aynı olmalı
public enum GiyimTuru { Ust, Alt, Elbise, Dis, Ayakkabi }
public enum Mevsim { Hepsi, Yaz, Gecis, Kis }
public enum Ortam { Gunluk, Resmi, Spor }

// Ekranda gösterilecek Türkçe yazılar (enum sırasıyla aynı sırada)
public static class Metinler
{
    public static readonly string[] Turler = { "Üst", "Alt", "Elbise", "Dış giyim", "Ayakkabı" };
    public static readonly string[] Mevsimler = { "Her mevsim", "Yaz", "Geçiş", "Kış" };
    public static readonly string[] Ortamlar = { "Günlük", "Resmi", "Spor" };
}

public class Parca
{
    public int Id { get; set; }
    public string Ad { get; set; } = "";
    public GiyimTuru Tur { get; set; }
    public string Renk { get; set; } = "";
    public Mevsim Mevsim { get; set; }
    public Ortam Ortam { get; set; }

    public string Ozet =>
        $"{Metinler.Turler[(int)Tur]} · {Renk} · {Metinler.Mevsimler[(int)Mevsim]} · {Metinler.Ortamlar[(int)Ortam]}";
}

public class KombinOnerisi
{
    public List<Parca> Parcalar { get; set; } = new();
    public List<string> Eksikler { get; set; } = new();
}

public class KayitliKombin
{
    public int Id { get; set; }
    public string Ad { get; set; } = "";
    public DateTime Tarih { get; set; }
    public List<Parca> Parcalar { get; set; } = new();

    public string ParcalarMetni => string.Join(", ", Parcalar.Select(p => p.Ad));
    public string TarihMetni => Tarih.ToLocalTime().ToString("dd.MM.yyyy HH:mm");
}

// API'ye gönderilen istekler
public record ParcaIstek(string Ad, GiyimTuru Tur, string Renk, Mevsim Mevsim, Ortam Ortam);

public record KombinIstek(string Ad, List<int> ParcaIdleri);
