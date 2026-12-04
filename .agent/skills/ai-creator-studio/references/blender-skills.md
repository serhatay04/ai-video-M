# Blender Skills (+ Blender MCP) Referans Rehberi

- **Resmi GitHub (`blender-skills`):** https://github.com/arjun988/blender-skills (MIT License, v1.3.0)
- **Resmi GitHub (`blender-mcp`):** https://github.com/ahujasid/blender-mcp
- **Dokümantasyon:** https://blender-skills.vercel.app/
- **Yerel Kütüphane Konumu:** `~/blender-skills` (`C:\Users\serha\blender-skills\.claude\skills\`)
- **Hazır Eklenti Dosyası:** `C:\Users\serha\blender-skills\blender-mcp-addon.py`
- **Hazır MCP Şablonu:** [../templates/blender-mcp.json](../templates/blender-mcp.json)

## Amaç
Modelleme, UV, PBR materyal, Geometry Nodes, ışıklandırma, kamera/sinematografi, rig/animasyon, oyun motoru (Unity/Unreal/Godot) ihracı ve 40+ sanat stili (lowpoly, anime, archviz, PSX horror, brutalist, isometric vb.) kapsayan **94 uzman skill** ile Blender'ı MCP üzerinden doğrudan yönetmek.

## Orkestrasyon İş Akışı (`blender-director`)

Her 3D görevde doğrudan modellemeye geçmeden önce `blender-director` sırasını izle:
1. **ANALYZE & PLAN:** Varlık türü (prop, karakter, çevre, araç), hedef platform (oyun/sinematik), poligon/doku bütçesi ve dışa aktarma formatını (`GLTF`, `FBX`, `USD`) belirle.
2. **BRIEF:** İşlem öncesi yapılandırılmış **Production Brief** özetini yaz; koleksiyonları baştan `COL_` önekiyle (`SM_`, `MAT_`, `LGT_`, `CAM_`) organize et.
3. **REFERANS GÖRSEL EŞLEŞTİRME (Görsel Verildiyse Zorunlu):**
   - Önce yazılı referans analizi -> Kamera eşleştirme (`CAM_*`) -> Silüet -> Ana yüzey kırılımları -> Detaylar -> Materyal & Işık (AgX) -> Ekran görüntüsü karşılaştırma döngüsü (en fazla 3 tur).
4. **EXECUTE & VALIDATE:** Blender MCP bağlıysa UI adımlarını anlatmak yerine doğrudan MCP araçlarıyla sahneyi oluştur ve teslim öncesi doğrulama kontrol listesini (`validation-checklist.md`) çalıştır.

## Blender & Blender MCP Kurulum Adımları (Windows)

> **Not:** Blender (`blender.exe`) sistemde kurulu değilse önce Blender 3.6+ / 4.x sürümünü kur:
> ```powershell
> winget install BlenderFoundation.Blender
> ```

1. **Blender Eklentisini Etkinleştir (Tek Seferlik Manuel Adım):**
   - Blender'ı aç -> **Edit -> Preferences -> Add-ons -> Install...**
   - İndirilmiş hazır eklenti dosyasını seç: `C:\Users\serha\blender-skills\blender-mcp-addon.py`
   - **Interface: Blender MCP** kutucuğunu işaretle.
2. **Bağlantıyı Başlat:**
   - 3D Viewport'ta **`N`** tuşuna bas -> **BlenderMCP** sekmesini aç -> **Connect to Claude** (varsayılan `localhost:9876` dinlemeye başlar).
3. **Antigravity MCP Yapılandırması:**
   - [templates/blender-mcp.json](../templates/blender-mcp.json) içindeki `"blender"` bloğunu `C:\Users\serha\.gemini\config\mcp_config.json` içindeki `"mcpServers"` altına ekle (`uvx` sistemde halihazırda `C:\Users\serha\.local\bin\uvx.exe` olarak kuruludur).
4. **Güvenlik Notu:** `execute_blender_code` Blender içinde doğrudan Python çalıştırır; ajan oturumlarından önce `.blend` dosyanızı mutlaka kaydedin.
