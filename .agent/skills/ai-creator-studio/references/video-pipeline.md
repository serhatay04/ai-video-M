# Kod Tabanlı Video Prodüksiyon Hattı (5 Temel Araç) Referans Rehberi

Bu hat; referans medya indirmeden altyazı çıkarmaya, HTML/CSS + GSAP motion graphics sahnelerini deterministik `.mp4` videosuna dönüştürmeden `-14 LUFS` yayın mastering aşamasına kadar 5 temel aracı birleştirir.

## Resmi Kaynaklar ve Lisanslar
1. **FFmpeg:** https://ffmpeg.org/ · https://github.com/FFmpeg/FFmpeg (LGPL v2.1+ / GPL v2+)
2. **yt-dlp:** https://github.com/yt-dlp/yt-dlp (Unlicense)
3. **OpenAI Whisper & Faster-Whisper:** https://github.com/openai/whisper (MIT) · https://github.com/SYSTRAN/faster-whisper (MIT)
4. **HyperFrames (HeyGen):** https://github.com/heygen-com/hyperframes · https://skills.sh/heygen-com/hyperframes (Apache-2.0)
5. **GSAP (GreenSock):** https://github.com/greensock/GSAP · https://gsap.com/ (Standard "No Charge" Webflow/GSAP License)

---

## 1. `yt-dlp` — İzinli Kaynaklardan Referans Video / Ses İndirme

> **Kural:** Yalnızca kendi videolarınız, açık lisanslı (CC0/CC-BY) içerikler veya kullanım iznine sahip olduğunuz kaynaklar için çalıştırın.

```bash
# En yüksek uyumlu MP4 (H.264 + AAC) olarak video indirme
yt-dlp -f "bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4]" --merge-output-format mp4 -o "assets/ref_%(id)s.%(ext)s" "<URL>"

# Yalnızca temiz ses (.mp3 veya .wav) çıkarma (Whisper / analiz için)
yt-dlp -x --audio-format mp3 --audio-quality 0 -o "assets/audio_%(id)s.%(ext)s" "<URL>"

# Belirli bir zaman aralığını keserek indirme (FFmpeg ile)
yt-dlp --download-sections "*00:00:10-00:00:25" -f "bv*[ext=mp4]+ba[ext=m4a]/b" --merge-output-format mp4 -o "assets/clip.mp4" "<URL>"
```

---

## 2. `Whisper` / `faster-whisper` — Zaman Damgalı `.srt` Altyazı Çıkarma

### Seçenek A: `faster-whisper` Betiği (Önerilen — CPU'da 4x Daha Hızlı ve Düşük Bellek)
Master Skill içindeki hazır yardımcı betiği kullan:
```powershell
python .agent/skills/ai-creator-studio/scripts/whisper_srt.py assets/speech.mp3 -o assets/captions.srt --model small --language tr
```

### Seçenek B: Resmi `whisper` CLI
```bash
whisper assets/speech.mp3 --model small --language Turkish --output_format srt --output_dir assets/
```

---

## 3. `GSAP` — Profesyonel Motion Graphics Kuralları

HyperFrames sahnelerinde tüm animasyonlar GSAP 3 ile kare-hassasiyetli (deterministic seekable) olarak yazılır:
- **Hazır Şablon:** [../templates/hyperframes-gsap/index.html](../templates/hyperframes-gsap/index.html)
- **Zorunlu Kayıt Deseni:**
  ```javascript
  const tl = gsap.timeline({ paused: true, defaults: { ease: "power3.out" } });
  tl.from("#hero-title-inner", { y: 48, opacity: 0, duration: 0.75 }, 0.2)
    .from(".metric-card", { y: 32, opacity: 0, stagger: 0.1, duration: 0.6 }, 0.55)
    .to("#scene-wrap", { scale: 1.03, duration: 4.0, ease: "none" }, 0);

  window.__timelines = window.__timelines || {};
  window.__timelines["main"] = tl;
  ```
- **Yasaklar:**
  - `.clip` elementinin kendisinde `autoAlpha`, `visibility` veya `display` anime etme -> her zaman içindeki bir alt elemanı (`#hero-title-inner`) anime et.
  - `left`, `top`, `width`, `height` yerine `x`, `y`, `scale`, `rotation`, `opacity` kullan.
  - GSAP'in transform uyguladığı elemana CSS içinde statik `transform` verme (GSAP üzerinden `gsap.set()` ile tanımla).
  - `repeat: -1`, `Date.now()` veya sabitlenmemiş `Math.random()` kullanma.

---

## 4. `HyperFrames` — HTML/CSS/JS Sahnelerinden Deterministik `.mp4` Render

```bash
# 1. Yeni proje oluşturma (veya templates/hyperframes-gsap şablonunu kopyalama)
npx hyperframes init my-video --skip-skills

# 2. Hızlı statik ve tam çalışma zamanı doğrulaması (ZORUNLU KAPI)
npx hyperframes lint
npx hyperframes check --json

# 3. Anahtar kareleri PNG olarak dışa aktarıp görsel kontrol yapma
npx hyperframes snapshot --at 0.5,2.0,4.5

# 4. Tarayıcıda canlı önizleme açma
npx hyperframes preview --background

# 5. MP4 olarak render alma (draft | looks | delivery)
npx hyperframes render --quality delivery -o renders/raw_render.mp4
```

**HTML Kontrat Özeti:**
- Kök sahne: `<div id="stage" data-composition-id="main" data-width="1920" data-height="1080" data-fps="30" data-duration="6">`
- Zamanlı her katman: `class="clip" data-start="0" data-duration="6" id="benzersiz-id"`
- Her `<audio>` etiketinin benzersiz bir `id` niteliği olmalıdır (`id` yoksa mikse dahil edilmez!).
- Güvenli alan: Görsel içerik `%90` action-safe, metin ve altyazılar `%80` title-safe alan içinde kalmalıdır.

---

## 5. `FFmpeg` — Kesme, Birleştirme, Altyazı Gömme ve `-14 LUFS` Normalizasyon

### A. Sosyal Medya Ses Normalizasyonu (`-14 LUFS` — Zorunlu Son Adım)
```bash
# Görüntüyü yeniden kodlamadan (-c:v copy) sesi -14 LUFS ve -1.5 dBTP hedefine normalize et
ffmpeg -y -i renders/raw_render.mp4 -c:v copy \
  -af "loudnorm=I=-14:TP=-1.5:LRA=11" \
  -ar 48000 -c:a aac -b:a 192k -movflags +faststart \
  renders/final_14lufs.mp4

# Mevcut LUFS değerini doğrulama (JSON raporu)
ffmpeg -i renders/final_14lufs.mp4 -af "loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json" -f null -
```

### B. Video + Dış Ses Miksajı (Video Sesi + SFX / Müzik) ve `-14 LUFS` Çıktı
```bash
ffmpeg -y -i renders/video_silent.mp4 -i audio/voiceover.wav -i audio/bgm.wav \
  -filter_complex "[1:a]volume=1.0[vo];[2:a]volume=0.18[bgm];[vo][bgm]amix=inputs=2:duration=first:dropout_transition=2,loudnorm=I=-14:TP=-1.5:LRA=11[aout]" \
  -map 0:v -map "[aout]" -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p \
  -c:a aac -b:a 192k -ar 48000 -movflags +faststart renders/final_mixed.mp4
```

### C. `.srt` Altyazıyı Videoya Yakma (Burn-in) veya Soft-Sub Ekleme
```bash
# Soft subtitle (açılıp kapanabilir altyazı izi)
ffmpeg -y -i renders/final_14lufs.mp4 -i assets/captions.srt -c copy -c:s mov_text renders/final_subtitled.mp4

# Kayıpsız hızlı kesme (trim)
ffmpeg -y -ss 00:00:02.000 -to 00:00:14.500 -i input.mp4 -c:v libx264 -crf 18 -c:a aac clip.mp4
```
