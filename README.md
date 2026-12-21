# AI Creator Studio Skill (`ai-creator-studio`)

**Antigravity** (ve `skills.sh` uyumlu tüm kodlama ajanları) için tarayıcı otomasyonu, 2D/3D animasyon, akıllı SFX sentezi ve kod tabanlı video prodüksiyon araçlarını tek bir modüler **Master Skill** altında toplayan temiz orkestrasyon deposu.

> Harici kütüphaneler (`lemo-opuscar`, `blender-skills` vb.) bu depoya kopyalanarak şişkinlik yaratılmaz; orijinal GitHub depolarına referans verilir ve kurulum betiği (`setup.ps1` / `setup.sh`) ile kullanıcı dizininde temiz şekilde kurulur.

---

## Birleştirilen Araçlar ve Görev Yönlendirmesi

| Katman | Araçlar | Görev |
| :--- | :--- | :--- |
| **Skill Keşfi** | `find-skills` (`npx skills`) | `skills.sh` üzerinden yeni yetenek arama ve kurma |
| **Tarayıcı Otomasyonu** | `agent-browser` (Brave) | `snapshot -i` ve `@eN` referanslarıyla düşük tokenlı arka plan web otomasyonu |
| **2D Koddan Film** | `lemo-opuscar` | 99 sanat tarzıyla koddan 2D animasyon, seslendirme ve müzik üretimi |
| **3D Sahne & Varlık** | `blender-skills` + `blender-mcp` | 94 uzman Blender skill'i ve MCP üzerinden 3D model, ışık, kamera ve render |
| **Akıllı SFX & Ses Analizi** | `earshot` (CLI + MCP) | 922 SFX tasarımı, 252 film SFX bankası, `earshot build` sentezi ve video ses senkron analizi |
| **Koddan Video Hattı** | `yt-dlp` + `Whisper` + `GSAP` + `HyperFrames` + `FFmpeg` | Referans medya -> `.srt` altyazı -> HTML/GSAP (`power3.out`) -> `.mp4` render -> `-14 LUFS` mastering |

---

## Kurulum

### Seçenek 1: Antigravity Çalışma Alanı veya Global Eşleme
Bu depoyu klonladıktan sonra bağımlılıkları tek komutla doğrulayın veya kurun:

```powershell
# Windows (PowerShell)
pwsh -ExecutionPolicy Bypass -File .agent/skills/ai-creator-studio/scripts/setup.ps1 -Mode check
pwsh -ExecutionPolicy Bypass -File .agent/skills/ai-creator-studio/scripts/setup.ps1 -Mode install
```

```bash
# macOS / Linux / Git Bash
sh .agent/skills/ai-creator-studio/scripts/setup.sh check
sh .agent/skills/ai-creator-studio/scripts/setup.sh install
```

### Seçenek 2: `npx skills` CLI ile Kurulum
```bash
npx skills add <github-kullanici-adi>/ai-creator-studio-skill -g -y
```

Detaylı kullanım kuralları için [.agent/skills/ai-creator-studio/SKILL.md](./.agent/skills/ai-creator-studio/SKILL.md) ve alt araç rehberleri için [.agent/skills/ai-creator-studio/references/](./.agent/skills/ai-creator-studio/references/) dizinine bakın.

---

## Kaynaklar / Credits

Bu proje aşağıdaki açık kaynak çalışmalarını referans alır ve birleştirir; tüm hakları ve lisansları ilgili geliştiricilere aittir:

1. **Vercel `skills` (`find-skills`):** https://github.com/vercel-labs/skills — *MIT License* (Dizin: https://skills.sh/)
2. **Vercel `agent-browser`:** https://github.com/vercel-labs/agent-browser — *Apache-2.0 License*
3. **Lemo Opuscar:** https://github.com/lemomo-ai/lemo-opuscar — *Kod: MIT License · Dokümanlar: CC BY-NC 4.0 (film yapım uyarlama izniyle) · Demo Filmler: CC BY 4.0* (Lemomo / LemoLab)
4. **Blender Skills:** https://github.com/arjun988/blender-skills — *MIT License* (MCP for Blender / eski `blender-mcp`: https://github.com/ahujasid/mcp-for-blender — *GPL-3.0 License*)
5. **Earshot:** https://github.com/Leonxlnx/earshot — *MIT License* (Modeller: *Apache-2.0* & *BSD-3-Clause*; Kamu malı ses verileri: *CC0*)
6. **FFmpeg:** https://github.com/FFmpeg/FFmpeg — *LGPL v2.1+ / GPL v2+*
7. **yt-dlp:** https://github.com/yt-dlp/yt-dlp — *The Unlicense*
8. **OpenAI Whisper & Faster-Whisper:** https://github.com/openai/whisper · https://github.com/SYSTRAN/faster-whisper — *MIT License*
9. **HyperFrames (HeyGen):** https://github.com/heygen-com/hyperframes — *Apache-2.0 License*
10. **GSAP (GreenSock):** https://github.com/greensock/GSAP — *Standard "No Charge" GSAP License*

---

## Lisans

Bu depodaki orkestrasyon dosyaları, şablonlar ve kurulum betikleri [MIT License](./LICENSE) ile lisanslanmıştır.
