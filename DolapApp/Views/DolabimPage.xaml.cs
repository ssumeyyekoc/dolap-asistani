using DolapApp.Models;
using DolapApp.Services;

namespace DolapApp.Views;

public partial class DolabimPage : ContentPage
{
    public DolabimPage()
    {
        InitializeComponent();
    }

    // Sayfa her göründüğünde (ekleme sayfasından dönünce de) liste yenilenir
    protected override async void OnAppearing()
    {
        base.OnAppearing();
        await Yukle();
    }

    private async Task Yukle()
    {
        try
        {
            ParcaListesi.ItemsSource = await ApiServisi.ParcalariGetir();
        }
        catch
        {
            await DisplayAlertAsync("Bağlantı hatası",
                "Sunucuya ulaşılamadı. API çalışıyor mu?", "Tamam");
        }
    }

    private async void EkleTiklandi(object? sender, EventArgs e)
    {
        await Navigation.PushAsync(new ParcaEklePage());
    }

    private async void SilTiklandi(object? sender, EventArgs e)
    {
        if (sender is not Button { BindingContext: Parca parca })
            return;

        bool onay = await DisplayAlertAsync("Parçayı sil",
            $"\"{parca.Ad}\" dolaptan silinsin mi?", "Sil", "Vazgeç");
        if (!onay)
            return;

        try
        {
            await ApiServisi.ParcaSil(parca.Id);
        }
        catch
        {
            await DisplayAlertAsync("Hata", "Silinemedi, bağlantıyı kontrol et.", "Tamam");
        }

        await Yukle();
    }
}
