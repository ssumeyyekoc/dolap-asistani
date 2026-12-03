namespace DolapApi.Models;

public enum GiyimTuru
{
    Ust,
    Alt,
    Elbise,
    Dis,
    Ayakkabi
}

public enum Ortam
{
    Gunluk,
    Resmi,
    Spor
}

public enum Mevsim
{
    Hepsi,
    Yaz,
    Gecis,
    Kis
}

// Dolaptaki bir giyim parçası
public class Parca
{
    public int Id { get; set; }
    public string Ad { get; set; } = "";
    public GiyimTuru Tur { get; set; }
    public string Renk { get; set; } = "";
    public Mevsim Mevsim { get; set; }
    public Ortam Ortam { get; set; }
    public DateTime EklenmeTarihi { get; set; } = DateTime.UtcNow;
}

// Kullanıcının beğenip sakladığı kombin. Parça numaraları "1,4,7" gibi tutulur.
public class KayitliKombin
{
    public int Id { get; set; }
    public string Ad { get; set; } = "";
    public string ParcaIdleri { get; set; } = "";
    public DateTime Tarih { get; set; } = DateTime.UtcNow;
}

// İstek (gelen veri) modelleri
public record ParcaIstek(string Ad, GiyimTuru Tur, string Renk, Mevsim Mevsim, Ortam Ortam);

public record KombinIstek(string Ad, List<int> ParcaIdleri);

// Kombin önerisinin cevabı
public record KombinOnerisi(List<Parca> Parcalar, List<string> Eksikler);
