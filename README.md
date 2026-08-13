# AutoHotkey AI Selector

Windows üzerinde `F1` tuşuyla 14 yapay zekâ servisini açan, AutoHotkey v2 tabanlı görsel seçici.

## Özellikler

- Seçili metni panoya kopyalar; otomatik yapıştırmaz veya göndermez.
- Servisi kullanıcının varsayılan tarayıcısında açar.
- Kartları yerel kullanım sayısına göre sıralar.
- Çoklu monitörde pencereyi imlecin bulunduğu ekranda ortalar.
- Fare, sayı tuşları, yön tuşları ve `Enter` ile kullanılabilir.
- API anahtarı, hesap bilgisi, telemetri veya arka plan ağ isteği içermez.

## Desteklenen servisler

Gemini, ChatGPT, Claude, Grok, Kimi, Meta AI, Qwen, Z.ai, DeepSeek, Mistral, Perplexity, Sakana Chat, Cursor ve Microsoft Copilot.

## Gereksinimler

- Windows 10 veya Windows 11
- [AutoHotkey v2](https://www.autohotkey.com/)

## Kurulum

1. Depoyu ZIP olarak indirin veya klonlayın.
2. `F1-YapayZeka-Secici.ahk` dosyasını AutoHotkey v2 ile çalıştırın.
3. Bir metin seçip `F1` tuşuna basın.
4. Açılacak servisi seçin; metni sitede `Ctrl+V` ile yapıştırın.

Kullanım sayaçları `%APPDATA%\AutoHotkeyAISelector\F1_AIUsage.ini` dosyasında yalnızca yerel olarak tutulur.

## Gizlilik ve güvenlik

- Araç seçili metni hiçbir internet servisine kendisi göndermez.
- Seçili metin Windows panosunda kalır; pano geçmişi veya pano yöneticisi kullanıyorsanız kendi saklama politikanız geçerlidir.
- Açılabilen adresler kaynak kodda sabit HTTPS URL’leridir.
- Kaynak kodu incelemeden üçüncü tarafça değiştirilmiş kopyaları çalıştırmayın.

## Lisans ve markalar

Kaynak kod MIT Lisansı ile sunulur. `Logolar/` altındaki marka adları ve görselleri ilgili sahiplerinin ticari markalarıdır; proje bu şirketlerle bağlantılı veya onlar tarafından onaylanmış değildir. Logo dosyaları MIT Lisansı kapsamına dahil değildir.
