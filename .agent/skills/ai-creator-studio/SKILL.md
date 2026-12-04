---
name: ai-creator-studio
description: >-
  Master orchestrator skill unifying browser automation (agent-browser), skill discovery (find-skills),
  2D code-driven film production (lemo-opuscar), 3D scene/asset pipelines (blender-skills + Blender MCP),
  procedural/learned SFX & audio analysis (earshot), and the 5-tool code-driven video production pipeline
  (yt-dlp, Whisper/faster-whisper, GSAP, HyperFrames, FFmpeg -14 LUFS). Activate this skill whenever the
  user asks to plan, automate, produce, edit, score, subtitle, or render 2D/3D animations, motion graphics,
  web-captured demos, sound effects, or end-to-end social/launch videos.
---

# AI Creator Studio — Unified Master Skill

Bu Master Skill, Antigravity ortamındaki tüm açık kaynak **tarayıcı otomasyonu, 2D/3D animasyon, akıllı ses tasarımı (SFX), kod tabanlı motion graphics ve video prodüksiyon** araçlarını tek merkezden yönlendirir.

---

## 1. Görev Yönlendirme Tablosu (Task Routing Matrix)

Gelen talebi analiz et ve aşağıdaki tabloya göre doğrudan ilgili alt araca/iş akışına yönlendir:

| Görev / İhtiyaç | Birincil Araç / Skill | Referans Dosyası | Ne Zaman Kullanılır? |
| :--- | :--- | :--- | :--- |
| **Tarayıcı Otomasyonu & Web Yakalama** | `agent-browser` (Brave) | [agent-browser.md](./references/agent-browser.md) | Web sayfalarını açma, form doldurma, tıklama, veri çekme, ürün ekranlarını yakalama (`snapshot -i` + `@eN`). |
| **Yeni Yetenek / Skill Keşfi** | `find-skills` (`npx skills`) | [find-skills.md](./references/find-skills.md) | Mevcut araçların kapsamadığı özel bir framework, şablon veya entegrasyon gerektiğinde (`skills.sh`). |
| **2D Kod Tabanlı Film & Animasyon** | `lemo-opuscar` | [lemo-opuscar.md](./references/lemo-opuscar.md) | 99 hazır sanat/çizim tarzından biriyle (Ukiyo-e, Watercolor, Impasto, Blueprint, Newsreel vb.) sıfırdan hikayeli 2D kısa film, seslendirme ve müzik üretimi. |
| **3D Model, Sahne, Kamera & Render** | `blender-skills` + Blender MCP | [blender-skills.md](./references/blender-skills.md) | 94 uzman 3D skill (`blender-director` orkestrasyonu) ve Blender MCP üzerinden oyun/sinematik 3D sahne, karakter, ışık ve kamera üretimi. |
| **Akıllı Ses Efektleri (SFX) & Ses Analizi** | `earshot` (CLI & MCP) | [earshot.md](./references/earshot.md) | 922 tasarımlık katalogdan veya 252 kod tabanlı film SFX bankasından (`earshot make`, `sfx`, `kit`) ses üretme, eksik sesleri `earshot build` ile sentezleme ve `timeline`/`critique` ile videoyu dinleyip zaman damgalarını doğrulama. |
| **Koddan Motion Graphics & Video Hattı** | `yt-dlp` + `Whisper` + `GSAP` + `HyperFrames` + `FFmpeg` | [video-pipeline.md](./references/video-pipeline.md) | Referans medya indirme (`.mp4`/`.mp3`), zaman damgalı `.srt` altyazı çıkarma, HTML/CSS + GSAP (`power3.out`) sahnelerini deterministik `.mp4`'e render etme ve `-14 LUFS` ses normalizasyonuyla yayına hazırlama. |

> **Çoklu Araç Orkestrasyonu Örneği (Uçtan Uca Ürün Lansman Videosu):**
> 1. `agent-browser` ile ürün web sitesinden gerçek verileri/ekranları yakala.
> 2. `HyperFrames` + `GSAP` ([şablon](./templates/hyperframes-gsap/index.html)) ile sahneleri ve kinetik tipografiyi kurgula (`npx hyperframes check --json`).
> 3. `earshot` (`earshot kit` veya `earshot make --set film`) ile geçiş/aksiyon anlarına (`peak_s` hizalı) SFX üret; konuşma varsa `Whisper` (`faster-whisper`) ile `.srt` çıkar.
> 4. `HyperFrames` ile videoyu `.mp4` olarak render et ve `FFmpeg` (`loudnorm=I=-14:TP=-1.5:LRA=11`) ile sesini `-14 LUFS` sosyal medya standardına normalize et.

---

## 2. Kritik Kullanım Kuralları (Zorunlu İlkeler)

### A. `agent-browser` (Tarayıcı Otomasyonu)
1. **Varsayılan Tarayıcı Brave:** Sistem genelinde Brave (`C:\Program Files\BraveSoftware\Brave-Browser\Application\brave.exe`) yapılandırılmıştır. Kullanıcı açıkça istemedikçe Chrome/Edge/Firefox başlatma ve ekranı/fareyi bloklamamak için arka planda (headless) çalıştır.
2. **İzole Oturum (`--session`):** Her yeni kabukta çakışmayı önlemek için `agent-browser session id --scope worktree --prefix task` ile oturum ID'si al ve tüm komutlarda `--session <id>` kullan; iş bitince `agent-browser --session <id> close` ile kapat.
3. **Ekran Görüntüsü Yerine `snapshot -i` ve `@eN`:** Koordinat tahmin etmek için ekran görüntüsü alma; `agent-browser --session <id> snapshot -i` çalıştır ve yalnızca `@e1`, `@e2` referanslarıyla (`click @e1`, `fill @e2 "..."`) etkileşime gir.
4. **Sayfa Değişiminde Yeniden Snapshot:** Her navigasyon, yönlendirme veya dinamik DOM güncellemesinden sonra eski `@eN` referansları geçersiz olur — bir sonraki işlemden önce **mutlaka tekrar `snapshot -i` al**.

### B. `FFmpeg` (Ses Normalizasyonu ve Mastering)
1. **`-14 LUFS` Sosyal Medya Standardı:** Teslim edilen tüm nihai videolar (YouTube, Reels, TikTok, X, LinkedIn) `loudnorm` filtresiyle **`-14 LUFS` entegre ses yüksekliği** ve **`-1.0` / `-1.5 dBTP` true peak** hedefine normalize edilmelidir:
   ```bash
   ffmpeg -y -i input.mp4 -c:v copy -af "loudnorm=I=-14:TP=-1.5:LRA=11" -ar 48000 -c:a aac -b:a 192k output_normalized.mp4
   ```
2. **Kodek ve Uyumluluk:** Web/sosyal medya teslimatlarında `libx264`, `-pix_fmt yuv420p` ve `-movflags +faststart` parametrelerini koru.

### C. `HyperFrames` + `GSAP` (Deterministik HTML -> MP4)
1. **Deterministik Zaman Çizelgesi:** `Date.now()`, sabitlenmemiş `Math.random()`, `setInterval` veya `repeat: -1` kullanma. Her sahnede duraklatılmış tek bir GSAP timeline oluştur (`gsap.timeline({ paused: true })`) ve `window.__timelines["<composition-id>"] = tl` olarak kaydet.
2. **Motion Kalitesi:** Ham `linear` geçişler yerine profesyonel easing eğrileri (`power3.out`, `power4.out`, `expo.out`) kullan; `left`/`top`/`width`/`height` yerine yalnızca GPU dostu `x`, `y`, `scale`, `rotation`, `opacity` özelliklerini anime et ve `.clip` kapsayıcısının kendi görünürlüğünü değil alt elemanlarını tween et.
3. **Render Öncesi Kapı (`check`):** `npx hyperframes render` çalıştırmadan önce mutlaka `npx hyperframes check --json` ile lint, runtime, layout ve kontrast hatalarını sıfırla.

### D. `earshot` (SFX & Ses Doğrulama)
1. **Tepe Noktası (`peak at`) Hizalaması:** `earshot make` çıktısındaki `clean` durumunu ve `peak at X.XX s` değerini oku. Bir geçiş efektinin (`whoosh`, `impact`) kare değişimine tam oturması için sesi `t_kare - peak_s` saniyesinde başlat.
2. **Eksik Sesi Uydurma, Sentezle:** Katalog `earshot makes no X` döndürdüğünde yedek sesi gerçekmiş gibi sunma; fiziksel bileşenlerini tanımlayarak `earshot build "X" -o out.wav --part "..." --part "..."` ile üret.
3. **Duyamadığın Sesi Ölçmeden Yorumlama:** Ses kalitesi veya senkronizasyonu hakkında yorum yapmadan önce `earshot measure`, `earshot timeline film.mp4` veya `earshot critique film.mp4` çıktısındaki sayısal verileri (`LUFS`, `z`, `offset_ms`) kontrol et.

### E. `lemo-opuscar` & `blender-skills` & `yt-dlp` / `Whisper`
1. **`lemo-opuscar`:** Kütüphane `~/lemo-opuscar` dizininde sparse clone olarak tutulur (`sh ~/.agents/skills/lemo-opuscar/scripts/setup.sh`). Render öncesi `DIRECTOR.md`, `TECHNIQUE.md` ve seçilen `styles/<slug>/STYLE.md` kurallarını eksiksiz uygula.
2. **`blender-skills`:** Modellemeye başlamadan önce `blender-director` üretim özetini (Production Brief: poligon bütçesi, pivot, `COL_` koleksiyon isimlendirmesi) çıkar. Blender MCP bağlıysa işlemleri doğrudan MCP üzerinden yürüt; Blender kurulu/açık değilse kullanıcıyı bilgilendir.
3. **`yt-dlp` & `Whisper`:** `yt-dlp` aracını yalnızca kullanıcının kendi içerikleri veya telif/kullanım izni bulunan açık kaynak/referans medyalar için kullan. Altyazı üretiminde yerel hız için `scripts/whisper_srt.py` (`faster-whisper`) veya `whisper <dosya> --output_format srt` kullan.

---

## 3. Kurulum ve Doğrulama Betikleri

Tüm bağımlılıkların durumunu tek komutla kontrol etmek veya eksik olanları sıfırdan kurmak için `./scripts/` altındaki betikleri çalıştır:

- **Windows (PowerShell):**
  ```powershell
  pwsh -ExecutionPolicy Bypass -File .agent/skills/ai-creator-studio/scripts/setup.ps1 -Mode check
  pwsh -ExecutionPolicy Bypass -File .agent/skills/ai-creator-studio/scripts/setup.ps1 -Mode install
  ```
- **macOS / Linux / Git Bash:**
  ```bash
  sh .agent/skills/ai-creator-studio/scripts/setup.sh check
  sh .agent/skills/ai-creator-studio/scripts/setup.sh install
  ```
- **Hızlı `.srt` Altyazı Çıkarma (`faster-whisper`):**
  ```powershell
  python .agent/skills/ai-creator-studio/scripts/whisper_srt.py input.mp4 -o subtitles.srt --model base
  ```

---

## 4. Detaylı Referans Rehberleri (`references/`)

İlgili göreve başlamadan önce yalnızca ihtiyacın olan alt aracın referans dosyasını oku (Progressive Disclosure):

- [references/find-skills.md](./references/find-skills.md) — `npx skills` arama, kalite doğrulama ve kurulum rehberi
- [references/agent-browser.md](./references/agent-browser.md) — Brave ile izole tarayıcı otomasyonu, `@eN` akışı ve JS eval
- [references/lemo-opuscar.md](./references/lemo-opuscar.md) — 99 kod tabanlı film stili, kurulum katmanları (`core`, `voice`, `music`) ve prodüksiyon döngüsü
- [references/blender-skills.md](./references/blender-skills.md) — 94 uzman Blender skill'i, `blender-director` iş akışı ve Blender MCP kurulumu
- [references/earshot.md](./references/earshot.md) — SFX üretimi, `earshot build` reçeteleri, film kitleri ve ses analizi (`timeline`, `sheet`, `critique`)
- [references/video-pipeline.md](./references/video-pipeline.md) — `yt-dlp`, `Whisper`/`faster-whisper`, `GSAP`, `HyperFrames` ve `FFmpeg (-14 LUFS)` uçtan uca üretim hattı
