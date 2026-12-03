using DolapApp.Models;
using DolapApp.Services;

namespace DolapApp.Views;

public partial class ParcaEklePage : ContentPage
{
    public ParcaEklePage()
    {
        InitializeComponent();

        TurSecici.ItemsSource = Metinler.Turler;
        MevsimSecici.ItemsSource = Metinler.Mevsimler;
        OrtamSecici.ItemsSource = Metinler.Ortamlar;

        // Varsayılan seçimler
        MevsimSecici.SelectedIndex = 0;
        OrtamSecici.SelectedIndex = 0;
    }

    private async void KaydetTiklandi(object? sender, EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(AdGirisi.Text) ||
            string.IsNullOrWhiteSpace(RenkGirisi.Text) ||
            TurSecici.SelectedIndex < 0)
        {
            await DisplayAlertAsync("Eksik bilgi",
                "Ad, tür ve renk alanlarını doldurun.", "Tamam");
            return;
        }

        var istek = new ParcaIstek(
            AdGirisi.Text.Trim(),
            (GiyimTuru)TurSecici.SelectedIndex,
            RenkGirisi.Text.Trim(),
            (Mevsim)MevsimSecici.SelectedIndex,
            (Ortam)OrtamSecici.SelectedIndex);

        try
        {
            bool basarili = await ApiServisi.ParcaEkle(istek);
            if (!basarili)
            {
                await DisplayAlertAsync("Hata", "Parça eklenemedi.", "Tamam");
                return;
            }
        }
        catch
        {
            await DisplayAlertAsync("Bağlantı hatası",
                "Sunucuya ulaşılamadı. API çalışıyor mu?", "Tamam");
            return;
        }

        await Navigation.PopAsync();
    }
}
