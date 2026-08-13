# AutoHotkey Yapay Zekâ Seçici

Windows üzerinde varsayılan `F1` kısayoluyla 14 yapay zekâ servisini açan, AutoHotkey v2 tabanlı görsel seçici.

![Program ekran görüntüsü](docs/ekran-goruntusu.png)

<details>
<summary>Hareketli kullanım gösterimini aç</summary>

![AutoHotkey Yapay Zekâ Seçici kullanım gösterimi](docs/kullanim.gif)

</details>

## Özellikler

- Seçili metni panoya kopyalar; otomatik yapıştırmaz veya göndermez.
- Servisi kullanıcının varsayılan tarayıcısında açar.
- Kartları yerel kullanım sayısına göre sıralar.
- Çoklu monitörde pencereyi imlecin bulunduğu ekranda ortalar.
- Fare, sayı tuşları, yön tuşları ve `Enter` ile kullanılabilir.
- Tepsi menüsünden kısayol kalıcı olarak değiştirilebilir.
- API anahtarı, hesap bilgisi, telemetri veya arka plan ağ isteği içermez.

## Desteklenen servisler

Gemini, ChatGPT, Claude, Grok, Kimi, Meta AI, Qwen, Z.ai, DeepSeek, Mistral, Perplexity, Sakana Chat, Cursor ve Microsoft Copilot.

## Gereksinimler

- Windows 10 veya Windows 11
- [AutoHotkey v2](https://www.autohotkey.com/)

## Kurulum

1. [Son sürüm ZIP paketini](https://github.com/baranseren/autohotkey-ai-selector/releases/latest) indirin ve klasöre çıkarın.
2. `Kur.cmd` dosyasına çift tıklayın.
3. Bir metin seçip `F1` tuşuna basın.
4. Açılacak servisi seçin; metni sitede `Ctrl+V` ile yapıştırın.

Kurucu, AutoHotkey v2 bulunmazsa resmî `v2.0.26` portable paketini indirir ve yayınlanan SHA-256 değeriyle doğrular. Uygulamayı `%LOCALAPPDATA%\AutoHotkeyAISelector` altına kurar; Başlat menüsüne ve Windows başlangıcına kısayol ekler.

## Kısayolu değiştirme

Sistem tepsisindeki AutoHotkey simgesine sağ tıklayıp **Kısayolu Değiştir...** seçeneğini kullanın. Örnek AutoHotkey v2 biçimleri: `F2`, `^!A` (`Ctrl+Alt+A`) ve `#Q` (`Win+Q`). Seçim `%APPDATA%\AutoHotkeyAISelector\F1_AIUsage.ini` içinde saklanır ve sonraki açılışta otomatik yüklenir.

Kullanım sayaçları `%APPDATA%\AutoHotkeyAISelector\F1_AIUsage.ini` dosyasında yalnızca yerel olarak tutulur.

## Gizlilik ve güvenlik

- Araç seçili metni hiçbir internet servisine kendisi göndermez.
- Seçili metin Windows panosunda kalır; pano geçmişi veya pano yöneticisi kullanıyorsanız kendi saklama politikanız geçerlidir.
- Açılabilen adresler kaynak kodda sabit HTTPS URL’leridir.
- Kaynak kodu incelemeden üçüncü tarafça değiştirilmiş kopyaları çalıştırmayın.

## Lisans, markalar ve sürüm notları

Kaynak kod MIT Lisansı ile sunulur. Ürün adları ilgili sahiplerinin ticari markalarıdır; proje bu şirketlerle bağlantılı veya onlar tarafından onaylanmış değildir. Arayüzdeki tek harfli renkli rozetler projeye özgüdür ve resmî marka logoları değildir. Ayrıntılar: [MARKALAR.md](MARKALAR.md). Sürüm geçmişi: [CHANGELOG.md](CHANGELOG.md).
