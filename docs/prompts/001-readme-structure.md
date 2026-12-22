# P-001: README'nin PDD yapısına uyarlanması

| | |
|---|---|
| **Tarih** | 2026-12-17 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.5) |
| **Durum** | Onaylandı |
| **Çıktı** | `README.md` (commit `db363a7`) |

> Bu kayıt, prompt düzeni kurulmadan önce yapılan işi belgelemek için P-002 ile birlikte sonradan eklendi.

## Öğrenci isteği

> Güncelle ve pushla

Bu istek, yapay zekânın şu sorusuna cevaptır: "README'yi hocanın klasör yapısına (`docs/01-project-overview.md`, `docs/prompts/` …) göre güncelleyip commit ve push edeyim mi?"

## Referans dokümanlar

- Dönem projesi duyurusu, 3. bölüm: örnek PDD dokümantasyon yapısı

## Prompt

Ayrı bir detaylı prompt yazılmadı; iş, yukarıdaki sohbet üzerinden yapıldı.

## Sonuç ve inceleme

- **Üretilen:** "PDD Yapısı" bölümü numaralı dokümanlara, `docs/modules/` ve `docs/prompts/` klasörlerine göre yeniden yazıldı. Gereksinim → Prompt → Kod → Test akışı eklendi. Veritabanı dokümanının yolu düzeltildi.
- **Değişmeyen:** Roller, modüller, koleksiyon listesi ve ekran listesi.
- **Test:** Yok (doküman).
