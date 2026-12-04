# Lemo Opuscar Referans Rehberi

- **Resmi GitHub:** https://github.com/lemomo-ai/lemo-opuscar
- **Stil Galerisi:** https://lemomo-ai.github.io/lemo-opuscar/
- **Lisans:** Kod: MIT License · Dokümanlar/Stil Rehberleri: CC BY-NC 4.0 (kendi filmlerinizi ticari dahil üretmek için açık uyarlama izniyle) · Demo Filmler/Görseller: CC BY 4.0 (`SecondFirst Pty Ltd / LemoLab`)
- **Gereksinimler:** Node.js 20+, FFmpeg 7+, Python 3.11+ (veya `uv`), Git Bash (`sh`)

## Amaç
15 kategoride **99 hazır sanat ve film tarzıyla** (Impasto Oil Painting, Watercolor Brush, Ukiyo-e, Chalkboard, Swiss Motion Graphics, Blueprint, Copperplate Engraving, 1920s Newsreel, Satellite Briefing vb.) veya kendi oluşturduğunuz özel tarzla (`~/lemo-my-styles/`), video üretim modeli kullanmadan tamamen **kodla (Canvas/WebGL kare-kare render + sentez/örneklem müzik + yerel TTS seslendirme)** kısa film ve animasyon üretmek.

## Kurulum ve Kütüphane Yönetimi

Lemo Opuscar kütüphanesi proje deposunu şişirmemek için kullanıcı ev dizininde (`~/lemo-opuscar`) **sparse checkout** olarak tutulur (büyük demo videoları indirilmez, yalnızca `core/` araçları, rehberler ve 99 `STYLE.md` çekilir):

```bash
# 1. Kütüphaneyi klonla/güncelle ve sistem araçlarını kontrol et (LIB=<yol> döner)
sh ~/.agents/skills/lemo-opuscar/scripts/setup.sh

# 2. Çekirdek render paketlerini kur (Node + Playwright headless shell + Python .venv)
sh ~/.agents/skills/lemo-opuscar/scripts/setup.sh deps

# 3. İhtiyaç halinde seslendirme (Kokoro ONNX TTS) ve müzik (numba/pluck) katmanlarını ekle
sh ~/.agents/skills/lemo-opuscar/scripts/setup.sh deps voice music

# 4. Yalnızca TREATMENT.md yazıldıktan sonra tek bir stilin teknik referans kodunu incelemek için:
sh ~/.agents/skills/lemo-opuscar/scripts/setup.sh demo <stil-slug>
```

## Üretim İş Akışı

1. **Stil ve Ön Sorular:** Kullanıcı bir stil seçmediyse konuya uygun 99 stilden öneri sun (`$LIB/styles/README.md`). Başlamadan önce tek turda konu detaylarını, kullanıcının kendi ses/müzik materyali olup olmadığını ve önce **storyboard** görmek isteyip istemediğini netleştir.
2. **Üç Temel Rehberi Oku (`$LIB` dizininden):**
   - `$LIB/AGENTS.md` — Uçtan uca stüdyo iş akışı
   - `$LIB/DIRECTOR.md` — Hikaye, ritim, kamera, ses tasarımı ve kalite kontrol listesi
   - `$LIB/TECHNIQUE.md` — Kare-kare render motoru (`core/render/still.mjs`), seslendirme ve miksaj
   - `$LIB/styles/<slug>/STYLE.md` — Seçilen stilin görsel ve işitsel kuralları
3. **Proje Klasörü ve Araç Çalıştırma:**
   - Her yeni film çalışma dizininde `<film-adi>/` klasöründe oluşturulur (`#` ve `?` karakterlerinden kaçın).
   - Render ve önizleme araçları `$LIB` içinden mutlak proje yoluyla çağrılır:
     ```bash
     cd "$HOME/lemo-opuscar" && node core/render/still.mjs "C:/proje/yolu/film-adi" 1.5 3
     ```
4. **Kendi Stilini Oluşturma:** `$LIB/MY-STYLES.md` adımlarını izleyerek mevcut bir stili özelleştirebilir veya sıfırdan oluşturup `~/lemo-my-styles/<isim>/` altında kalıcı olarak saklayabilirsin.
