# AI Creator Studio — Master Skill

Antigravity ve modern yapay zeka kodlama ajanları için **tarayıcı otomasyonu, skill keşfi, kod tabanlı 2D/3D animasyon, akıllı ses tasarımı (SFX) ve uçtan uca video prodüksiyon** araçlarını tek bir modüler çatı altında birleştiren **Master Skill** paketi.

Harici depoları kopyalayarak repoyu şişirmek yerine tüm orijinal açık kaynak projelere doğrudan referans verir ve `scripts/setup.ps1` / `scripts/setup.sh` betikleriyle tek komutla temiz bir şekilde kurar.

---

## Klasör Yapısı

```text
.agent/skills/ai-creator-studio/
├── SKILL.md                           # Ajan yönlendirme tablosu ve zorunlu çalışma kuralları
├── README.md                          # Kurulum rehberi ve orijinal GitHub kaynak/lisans referansları
├── references/                        # Alt araçların detaylı CLI, MCP ve iş akışı rehberleri
│   ├── find-skills.md                 # Vercel skills CLI & skills.sh keşif rehberi
│   ├── agent-browser.md               # Brave üzerinde snapshot -i & @eN tarayıcı otomasyonu
│   ├── lemo-opuscar.md                # 99 çizim/film stiliyle koddan 2D kısa film üretimi
│   ├── blender-skills.md              # 94 uzman Blender 3D skill + Blender MCP kurulumu
│   ├── earshot.md                     # Kod tabanlı SFX üretimi, build reçeteleri ve ses analizi
│   └── video-pipeline.md              # yt-dlp + Whisper + GSAP + HyperFrames + FFmpeg (-14 LUFS)
├── scripts/                           # Tek komutla doğrulama, kurulum ve altyazı yardımcı betikleri
│   ├── setup.ps1                      # Windows PowerShell kontrol/kurulum betiği
│   ├── setup.sh                       # macOS / Linux / Git Bash kontrol/kurulum betiği
│   └── whisper_srt.py                 # faster-whisper ile hızlı yerel .srt altyazı üretici
└── templates/                         # Başlangıç şablonları ve MCP yapılandırmaları
    ├── blender-mcp.json               # Blender MCP örnek sunucu yapılandırması
    └── hyperframes-gsap/
        └── index.html                 # Deterministik HyperFrames + GSAP (power3.out) sahne şablonu
```

---

## Hızlı Kurulum ve Doğrulama

### 1. Skill Kurulumu (`npx skills` veya Manuel)

```bash
# GitHub üzerinden doğrudan kurulum (yayınlandıktan sonra):
npx skills add <kullanici-adi>/ai-creator-studio-skill -g -y
```

### 2. Tüm Bağımlılıkları Kontrol Etme ve Kurma

**Windows (PowerShell):**
```powershell
# Yalnızca mevcut kurulumları ve sürümleri doğrula:
pwsh -ExecutionPolicy Bypass -File .agent/skills/ai-creator-studio/scripts/setup.ps1 -Mode check

# Eksik olan tüm CLI araçlarını, Python paketlerini ve harici kütüphaneleri kur:
pwsh -ExecutionPolicy Bypass -File .agent/skills/ai-creator-studio/scripts/setup.ps1 -Mode install
```

**macOS / Linux / Git Bash:**
```bash
sh .agent/skills/ai-creator-studio/scripts/setup.sh check
sh .agent/skills/ai-creator-studio/scripts/setup.sh install
```

---

## Kaynaklar / Credits (Açık Kaynak Referansları ve Lisanslar)

Bu Master Skill, aşağıdaki açık kaynak projelerin üzerine inşa edilmiş bir orkestrasyon ve entegrasyon katmanıdır. Tüm telif hakları ve lisans koşulları ilgili proje sahiplerine aittir:

| # | Araç / Proje | Resmi GitHub / Kaynak Bağlantısı | Lisans | Açıklama |
| :- | :--- | :--- | :--- | :--- |
| 1 | **Vercel `skills` (`find-skills`)** | [github.com/vercel-labs/skills](https://github.com/vercel-labs/skills) · [skills.sh](https://skills.sh/) | MIT License | Açık ajan skill ekosistemi keşif ve paket yöneticisi (`npx skills`). |
| 2 | **Vercel `agent-browser`** | [github.com/vercel-labs/agent-browser](https://github.com/vercel-labs/agent-browser) | Apache-2.0 License | `snapshot -i` ve `@eN` referanslarıyla düşük tokenlı tarayıcı otomasyonu. |
| 3 | **Lemo Opuscar** | [github.com/lemomo-ai/lemo-opuscar](https://github.com/lemomo-ai/lemo-opuscar) | Kod: MIT · Rehberler: CC BY-NC 4.0 (film üretim izniyle) · Demolar: CC BY 4.0 | Lemomo (LemoLab) tarafından geliştirilen, 99 sanat tarzıyla kod tabanlı 2D film ve müzik üretim kütüphanesi. |
| 4 | **Blender Skills** | [github.com/arjun988/blender-skills](https://github.com/arjun988/blender-skills) | MIT License | 3D modelleme, sahne, ışık, kamera ve oyun motoru ihracı için 94 uzman Blender skill paketi. |
| — | **MCP for Blender** *(eski: `blender-mcp`)* | [github.com/ahujasid/mcp-for-blender](https://github.com/ahujasid/mcp-for-blender) | GPL-3.0 License | Blender ile MCP istemcileri arasında doğrudan soket/Python köprüsü kuran eklenti ve sunucu. |
| 5 | **Earshot** | [github.com/Leonxlnx/earshot](https://github.com/Leonxlnx/earshot) | MIT License (Modeller: Apache-2.0 / BSD-3-Clause; Kayıt verileri: CC0) | Kod tabanlı SFX üretimi (`make`, `sfx`, `kit`), fiziksel reçete sentezi (`build`) ve CPU tabanlı ses analizi. |
| 6 | **FFmpeg** | [github.com/FFmpeg/FFmpeg](https://github.com/FFmpeg/FFmpeg) · [ffmpeg.org](https://ffmpeg.org/) | LGPL v2.1+ / GPL v2+ | Video kesme, birleştirme, kodek dönüştürme ve `-14 LUFS` `loudnorm` ses mastering motoru. |
| 7 | **yt-dlp** | [github.com/yt-dlp/yt-dlp](https://github.com/yt-dlp/yt-dlp) | The Unlicense | İzinli kaynaklardan referans video ve ses indirme CLI aracı. |
| 8 | **Whisper / Faster-Whisper** | [github.com/openai/whisper](https://github.com/openai/whisper) · [github.com/SYSTRAN/faster-whisper](https://github.com/SYSTRAN/faster-whisper) | MIT License | Konuşma seslerinden zaman damgalı `.srt` altyazı çıkaran yerel konuşma tanıma modelleri. |
| 9 | **HyperFrames (HeyGen)** | [github.com/heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) | Apache-2.0 License | HTML, CSS ve JS kompozisyonlarını kare hassasiyetiyle deterministik `.mp4` videolara dönüştüren motor. |
| 10 | **GSAP (GreenSock)** | [github.com/greensock/GSAP](https://github.com/greensock/GSAP) · [gsap.com](https://gsap.com/) | Standard "No Charge" GSAP License | Profesyonel web ve motion graphics zaman çizelgesi (`power3.out` vb.) animasyon kütüphanesi. |

---

## Lisans

Bu depodaki birleştirici Master Skill yönergeleri, kurulum betikleri ve şablon dosyaları [MIT Lisansı](../../../LICENSE) altında sunulmaktadır. Kurulum betiğinin çektiği harici araçlar kendi orijinal lisanslarına tabidir.
