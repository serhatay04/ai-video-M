# Earshot (Akıllı SFX Sentezi & Ses Analizi) Referans Rehberi

- **Resmi GitHub:** https://github.com/Leonxlnx/earshot
- **Ses Kataloğu Önizleme:** https://leonxlnx.github.io/earshot-site/
- **Lisans:** MIT License (Kod: MIT; üretilen tüm sesler ticari dahil serbest kullanıma açıktır; öğrenilmiş modeller CC0 / kamu malı kayıtlardan türetilmiştir)
- **Gereksinimler:** Python 3.10+ (yalnızca CPU kullanır, GPU gerekmez), FFmpeg (`mp3`/`ogg`/`webm`/`mp4` için)

## Amaç
1. **Ses Üretimi (`make`, `sfx`, `kit`):** 922 tasarımlık katalogdan (309 kamu malı kayıttan öğrenilmiş gerçekçi foley + UI + ambiyans + 252 kod tabanlı film SFX bankası) milisaniye ve LUFS kontrollü ses efektleri üretmek.
2. **Eksik Sesleri Sentezleme (`build`, `recipe`):** Katalogda olmayan karmaşık sesleri fiziksel katmanlarını tanımlayarak kodla birleştirmek ve dinleme modeliyle (`CLAP` + `AST`) doğrulamak.
3. **Videoyu ve Miksi Dinleme (`timeline`, `sheet`, `critique`, `measure`):** Ajanın duyamadığı ses dosyalarını ve `.mp4` videolarını analiz ederek kesme noktalarıyla senkronizasyonu (`offset_ms`), ses yüksekliğini (`LUFS`) ve gerçekçiliği ölçmek.

## Kurulum Komutları

```powershell
# CLI + MCP + analiz ve görselleştirme ekstralarıyla kurulum (uv otomatik CPU torch seçer)
uv tool install --python 3.12 "earshot[mcp,measure,images,listen] @ git+https://github.com/Leonxlnx/earshot"

# Resmi ajan skill'lerini (earshot + real-sound) global olarak ekle
npx -y skills add Leonxlnx/earshot -g -y

# Kurulum durumunu kontrol et (modelleri önceden indirmek istersen --fetch ekle)
earshot doctor
```

## Temel Komutlar ve İş Akışları

### 1. Tekil SFX ve Hazır Set Üretimi (Modelsiz, Birkaç Saniye)
```bash
# Tek bir ses üret (çıktıda peak at ve clean değerlerini mutlaka oku!)
earshot make "a crisp fast air whoosh" -o sfx/whoosh.wav
earshot make "a soft low thump when a card appears" -o sfx/pop.wav

# Bütünleşik set üretimi (ui | game | arcade | film)
earshot make --set film -o audio/film_sfx --format wav

# Özel JSON spesifikasyonuyla dengelenmiş sahne sesleri üretimi
earshot make --spec audio/scene_spec.json -o audio/sfx
```

### 2. Kod Tabanlı Filmler İçin SFX Kiti (`sfx` & `kit`)
```bash
# Film türüne göre hazır kit başlat (calm | crisp | minimal | launch)
earshot kit init --preset launch -o audio/kit.json
earshot kit render audio/kit.json --out audio/kit
earshot kit check audio/kit.json --out audio/kit
```
- `kit.lock.json` her efektin ölçülmüş `onset`, `peak` ve `end` saniyelerini tutar.
- **Zamanlama Kuralı:** Bir geçiş efektinin (`whoosh/sweep`, örn. `peak at 0.30 s`) `12.00 s`'deki sahne kesmesine tam oturması için sesi `12.00 - 0.30 = 11.70 s` noktasında başlat!

### 3. Katalogda Olmayan Sesi İnşa Etme (`earshot build`)
`earshot make` çıktısında `earshot makes no X` uyarısı görürsen yedek sesi kullanma; fiziksel parçalarını tanımla:
```bash
earshot build "a stampede of horses" -o stampede.wav \
  --part "hundreds of hoofbeats, for 6 s, getting louder" \
  --part "a low rumble under everything, soft" \
  --part "a horse neighing, twice, far"
```
Çıktıdaki `fit:` (`z >= 3.0` ve ikinci kulak onayı -> `sounds like it`) ve `still off:` satırlarını kontrol et.

### 4. Video Ses Analizi ve Senkron Kontrolü
```bash
# Modelsiz hızlı LUFS, True Peak (dBTP), LRA ve spektrum ölçümü
earshot measure output.mp4

# Video kare kesmeleriyle ses olaylarının senkronizasyon dökümü
earshot timeline output.mp4 --detail low

# Görsel inceleme sayfası (kareler + spektrogram + LUFS + senkron işaretçileri)
earshot sheet output.mp4 -o review_sheet.png

# Profesyonel lansman filmleri profiline göre puan kartı ve zaman damgalı düzeltmeler
earshot critique output.mp4 --fast
```

## MCP Sunucu Yapılandırması (`mcp_config.json`)
Çoklu dinleme çağrılarında modellerin bellekte hazır kalması için MCP sunucusu kullanılır:
```json
{
  "earshot": {
    "command": "C:\\Users\\serha\\.local\\bin\\earshot.exe",
    "args": ["mcp"],
    "env": {
      "EARSHOT_THREADS": "3"
    }
  }
}
```
