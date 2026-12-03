using DolapApp.Models;
using DolapApp.Services;

namespace DolapApp.Views;

public partial class KaydedilenlerPage : ContentPage
{
    public KaydedilenlerPage()
    {
        InitializeComponent();
    }

    protected override async void OnAppearing()
    {
        base.OnAppearing();
        await Yukle();
    }

    private async Task Yukle()
    {
        try
        {
            KombinListesi.ItemsSource = await ApiServisi.KombinleriGetir();
        }
        catch
        {
            await DisplayAlertAsync("Bağlantı hatası",
                "Sunucuya ulaşılamadı. API çalışıyor mu?", "Tamam");
        }
    }

    private async void SilTiklandi(object? sender, EventArgs e)
    {
        if (sender is not Button { BindingContext: KayitliKombin kombin })
            return;

        bool onay = await DisplayAlertAsync("Kombini sil",
            $"\"{kombin.Ad}\" silinsin mi?", "Sil", "Vazgeç");
        if (!onay)
            return;

        try
        {
            await ApiServisi.KombinSil(kombin.Id);
        }
        catch
        {
            await DisplayAlertAsync("Hata", "Silinemedi, bağlantıyı kontrol et.", "Tamam");
        }

        await Yukle();
    }
}
