# P-002: Prompt kaydı ve commit düzeni

| | |
|---|---|
| **Tarih** | 2026-12-22 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/prompts/README.md`, `docs/prompts/_template.md`, `docs/prompts/001-readme-structure.md`, `CONTRIBUTING.md`, `README.md` |

## Öğrenci isteği

> adım adım projedeki promtları tutmalyız hocanın istediği gibi ve aynı zamanda commitker de düzgün olmalı

## Referans dokümanlar

- Dönem projesi duyurusu, 3. bölüm (PDD) ve 7. bölüm (beklentiler)
- `README.md`

## Prompt

Ayrı bir detaylı prompt yazılmadı. Yapay zekâ, isteği ve duyurudaki şu beklentileri temel aldı:

- Yapay zekâya hangi aşamada hangi komutun verildiği kayıt altına alınmalı.
- Gereksinimden prompta, prompttan koda ve teste kadar süreç takip edilebilmeli.
- Prompt dokümanları ile uygulamanın gerçek durumu tutarlı kalmalı.

## Sonuç ve inceleme

- **Üretilen:** Numaralı prompt kaydı, kayıt şablonu ve commit kuralları. Commitler prompt numarasıyla eşleşir.
- **İncelemede bulunan:** Öğrenci düzenin sürdürülmesini istedi: "prompt saklama ve commit push adımlarını unutma".
- **Test:** Yok (doküman).
