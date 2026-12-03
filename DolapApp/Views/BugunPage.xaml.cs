using DolapApp.Models;
using DolapApp.Services;

namespace DolapApp.Views;

public partial class BugunPage : ContentPage
{
    private KombinOnerisi? oneri;

    public BugunPage()
    {
        InitializeComponent();
        OrtamSecici.ItemsSource = Metinler.Ortamlar;
        OrtamSecici.SelectedIndex = 0;
    }

    private async void OnerTiklandi(object? sender, EventArgs e)
    {
        if (!int.TryParse(SicaklikGirisi.Text, out int sicaklik) || sicaklik < -30 || sicaklik > 50)
        {
            await DisplayAlertAsync("Sıcaklık", "-30 ile 50 arasında bir sayı yaz.", "Tamam");
            return;
        }

        try
        {
            oneri = await ApiServisi.KombinOner(sicaklik, (Ortam)OrtamSecici.SelectedIndex);
        }
        catch
        {
            await DisplayAlertAsync("Bağlantı hatası",
                "Sunucuya ulaşılamadı. API çalışıyor mu?", "Tamam");
            return;
        }

        SonucListesi.ItemsSource = oneri.Parcalar;

        // Eksik parça varsa kullanıcıya söyle
        EksikEtiketi.IsVisible = oneri.Eksikler.Count > 0;
        EksikEtiketi.Text = oneri.Eksikler.Count > 0
            ? "Dolabında eksik: " + string.Join(", ", oneri.Eksikler)
            : "";

        // Kaydedilecek parça yoksa kaydet düğmesi görünmez
        KaydetButonu.IsVisible = oneri.Parcalar.Count > 0;
    }

    private async void KaydetTiklandi(object? sender, EventArgs e)
    {
        if (oneri == null || oneri.Parcalar.Count == 0)
            return;

        string? ad = await DisplayPromptAsync("Kombini kaydet", "Kombine bir ad ver:");
        if (string.IsNullOrWhiteSpace(ad))
            return;

        try
        {
            bool basarili = await ApiServisi.KombinKaydet(ad.Trim(), oneri.Parcalar.Select(p => p.Id).ToList());
            await DisplayAlertAsync(basarili ? "Kaydedildi" : "Hata",
                basarili ? "Kombin Kaydettiklerim sekmesine eklendi." : "Kaydedilemedi.", "Tamam");
        }
        catch
        {
            await DisplayAlertAsync("Bağlantı hatası",
                "Sunucuya ulaşılamadı. API çalışıyor mu?", "Tamam");
        }
    }
}
