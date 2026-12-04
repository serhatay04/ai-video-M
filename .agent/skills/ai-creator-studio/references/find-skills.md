# Vercel `find-skills` (`skills` CLI) Referans Rehberi

- **Resmi GitHub:** https://github.com/vercel-labs/skills
- **Skill Dizini:** https://skills.sh/
- **Lisans:** MIT License
- **Gereksinim:** Node.js >= 22.20 (`npx skills`)

## Amaç
Açık kaynak ajan skill ekosisteminde (`skills.sh`) yeni yetenekler aramak, güvenlik/popülerlik kriterlerine göre doğrulamak ve projeye veya global ortama (`Antigravity` dahil) kurmak.

## Temel Komutlar

```bash
# Anahtar kelimeye göre skill arama
npx skills find "motion graphics"
npx skills find "threejs" --owner vercel-labs

# Global olarak (-g) onay sormadan (-y) kurulum
npx skills add vercel-labs/skills --skill find-skills -g -y
npx skills add heygen-com/hyperframes --skill hyperframes -g -y

# Kurulu skill'leri listeleme ve güncelleme
npx skills list
npx skills check
npx skills update

# Kurmadan tek seferlik skill yönergesi okuma
npx skills use <owner/repo>@<skill>

# Proje bağımlılıklarından (skills-lock.json) geri yükleme
npx skills install
```

## Kalite ve Güvenlik Doğrulama Kuralları
Bir skill önermeden veya kurmadan önce şu 3 kriteri mutlaka kontrol et:
1. **Kurulum Sayısı:** `1K+` kurulumlu paketleri tercih et; `100` altındaki paketlere şüpheyle yaklaş.
2. **Yayıncı İtibarı:** Resmi ve bilinen organizasyonları (`vercel-labs`, `heygen-com`, `anthropics`, `microsoft` vb.) önceliklendir.
3. **Güvenlik Taraması:** `npx skills add` çıktısındaki Gen / Socket / Snyk güvenlik değerlendirmelerini incele; şüpheli betikler barındıran paketleri çalıştırma.
