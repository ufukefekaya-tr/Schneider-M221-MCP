# Schneider Modicon M221 MCP

![%I0.0 ve ters %I0.1 seri bağlı, çıkış %M0](turkce/ornek.svg)

Sensör koşullarını Türkçe tarif edin. Asistanınız koşulları denetleyip Modicon M221 için bir **Machine Expert – Basic proje dosyasına** yazabilir. Kaydı yeniden okuyarak gerçek komutları görebilirsiniz.

**[Kaynak ZIP'ini indir](https://github.com/ufukefekaya-tr/Schneider-M221-MCP/archive/refs/heads/main.zip)** · [Kurulum](#kurulum) · [Türkçe örnek](#uygulama) · [Hata bildir](https://github.com/ufukefekaya-tr/Schneider-M221-MCP/issues/new?template=01-turkce.yml) · [Özgün belge](README.upstream.md)

| Başlık | Ayrıntı |
|---|---|
| **Hedef** | EcoStruxure Machine Expert – Basic · M221 |
| **Çıktı** | `.smbp` · ilk POU içinde IL komutları |
| **Bilgisayar** | Windows · Python 3.10+ ve Python Launcher (`py`) |
| **İlk adım** | TM221M16R ve TM221C24R şablonlarını listeleyin. |

> **Türkçe topluluk sürümü** · [Ufuk Efe Kaya](https://github.com/ufukefekaya-tr) tarafından hazırlanan kurulum ve kullanım rehberi. MCP sunucusu [Wayan123/multi-plc-agent](https://github.com/Wayan123/multi-plc-agent) projesinden gelir. Üreticiden bağımsızdır.

## Kurulum

ZIP'i açın veya aşağıdaki komutlarla indirin. ZIP kullandıysanız `README.md` ve `turkce` klasörünü birlikte gördüğünüz dizinde PowerShell açın.

```powershell
git clone https://github.com/ufukefekaya-tr/Schneider-M221-MCP.git
cd Schneider-M221-MCP
```

Bu depo birden fazla PLC ailesini içerir. Yardımcı yalnızca [Schneider modülünü](backends/schneider/schneider_mcp/) başlatacak ayarı üretir. Dosya işlemleri için Python standart kütüphanesi yeterlidir.

```powershell
py -3 --version
.\turkce\MCP-Ayar.ps1
```

İlk ayarda proje oluşturma ve program yazma kapalıdır. `list_templates` ve `read_program` ile başlayın. Dosya yazmayı açmak için `.\turkce\MCP-Ayar.ps1 -Yazma` komutuyla yeni ayarı üretin. TOML için `-Yazma -Bicim toml` seçeneklerini birlikte kullanın. Yazma açıkken yalnızca deneme dosyasıyla çalışın.

### Yapay zekâ asistanına bağlama

1. [MCP-Ayar.ps1](turkce/MCP-Ayar.ps1) kurulu klasörün tam yolunu kullanarak **JSON** ayarını ekrana yazar. Sunucuyu başlatmaz ve mevcut ayarlarınızı değiştirmez.
2. `mcpServers` kullanan bir istemcide `schneider-m221` kaydını mevcut sunucuların yanına ekleyin. TOML kullanan bir istemci için `.\turkce\MCP-Ayar.ps1 -Bicim toml` çalıştırın. Yalnızca istemcinize uygun biçimi kullanın.
3. İstemciyi yeniden başlatın ve `schneider-m221` araçlarını kontrol edin. MCP sunucusu yerelde `stdio` üzerinden çalışır. Kullandığınız yapay zekâ hizmetine gönderilen proje içeriğini ayrıca kontrol edin.

[Elle düzenlenebilir JSON örneği](turkce/istemci.json) `C:\MCP\Schneider-M221-MCP` dizinini varsayar. Yolları kendi klasörünüze uyarlayın. PowerShell betikleri kısıtlıysa kurumunuzun onayladığı kurulum yolunu izleyin.

## Uygulama

### İlk kontrol

> `list_templates` ve `instructions` araçlarını kullan. Desteklenen M221 modellerini ve kontak türlerini listele. Dosya oluşturma.

### İki seviye bilgisinden talep biti üretme

Yazma açıkken boş bir çalışma klasörü seçin. Aşağıdaki örnekte `%M0` bir iç bellek bitidir.

> TM221M16R şablonundan seçtiğim klasöre `SuDeposu.smbp` oluştur. Dosya varsa dur. İlk ağda `%I0.0` normalde açık, `%I0.1` normalde kapalı kontak olsun. İkisini seri bağla ve sonucu `%M0` bitine yaz. Önce `validate` ile denetle. Sonuç temizse `write_program` kullan. Ardından `read_program` ile dosyayı geri oku ve kaydedilen IL komutlarını göster. Derleme veya cihaza aktarım yapma.

Beklenen komutlar aşağıdaki sıradadır.

```text
LD %I0.0
ANDN %I0.1
ST %M0
```

**Dikkat.** `write_program` ilk POU'daki ağların tamamını değiştirir. Sunucu `.bak` oluştursa da asıl projenizin kopyasını ayrı tutun. İlk kayıt IL biçimindedir. Grafik Ladder dönüşümü ayrıca yapılır.

## Neyi doğruladık?

M221 modülünün **57 testi geçti**. Yukarıdaki mantık TM221M16R/G şablonuna yazıldı. Sunucuyu kapatıp ayrı bir MCP süreciyle `SuDeposu.smbp` dosyasını okuduğumuzda aynı üç IL komutunu gördük. Bu denemede Machine Expert – Basic derlemesi ve fiziksel PLC testi yapılmadı.

## Sorun giderme

- **`No module named schneider_mcp`** — Klasörü taşıdıysanız ayarı yeniden üretin. İstemcinin `PYTHONPATH` değerini sunucuya aktardığını kontrol edin.
- **`writing is disabled`** — Deneme dosyasına yazmak için `-Yazma` ile ayarı yeniden üretip istemcideki kaydı yenileyin.
- **IDE üzerinden derleme** — Lisanslı Machine Expert – Basic kurulu Windows makinesinde aşağıdaki isteğe bağlı kurulumu kullanın. `compile` masaüstünü kullanır. `to_ladder=true` grafik dönüşümü yaparak dosyayı kaydeder.

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install pywinauto pywin32
.\turkce\MCP-Ayar.ps1 -Yazma -ArayuzPython .\.venv\Scripts\python.exe
```

[Schneider örneklerini inceleyin](examples/schneider/).

**Güvenli kullanım** — İlk denemede çevrimdışı bir proje kopyası kullanın. Orijinali yedekleyin. Üretilen projeyi yetkili bir mühendis incelemeli. Fiziksel sisteme aktarım bu rehberin kapsamı dışındadır.

## Geri bildirim ve lisans

[Bu depoya Türkçe hata bildirimi açın](https://github.com/ufukefekaya-tr/Schneider-M221-MCP/issues/new?template=01-turkce.yml). Yazılım sürümünü, kullandığınız istemciyi ve sorunu tekrarlayan adımları paylaşın. Müşteri projesini, özel adresleri ve erişim bilgilerini paylaşmayın.

- **Asıl proje** · [Wayan123/multi-plc-agent · 995a314e](https://github.com/Wayan123/multi-plc-agent/tree/995a314e99c9aa6c115d3cd7aa36e86edd5df2be) · Wayan Dadang ve multi-plc-agent katkıcıları
- **Değişiklik kaydı · 21 Aralık 2026** · Ufuk Efe Kaya, ana README'yi Türkçe rehberle değiştirdi. Özgün metin [README.upstream.md](README.upstream.md) olarak korundu. Kurulum yardımcısı, örnek görsel, bağlantı ayarı ve Türkçe hata formu eklendi. MCP motoru değiştirilmedi.
- **Lisans** · [Apache-2.0](LICENSE). [NOTICE](NOTICE) ve [katkı kuralları](CONTRIBUTING.md) korunmuştur. Diğer üreticilerin ayrı dağıtılan araçları kendi lisanslarına tabidir. Üretici yazılımları ve markaları kendi hak sahiplerine aittir.
