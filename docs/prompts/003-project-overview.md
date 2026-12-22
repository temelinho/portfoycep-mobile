# P-003: Proje genel bakış dokümanı

| | |
|---|---|
| **Tarih** | 2026-12-22 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/01-project-overview.md`, `README.md` (teknoloji tablosu) |

## Öğrenci isteği

> adım adım projedeki promtları tutmalyız hocanın istediği gibi ve aynı zamanda commitker de düzgün olmalı

Bu istek, yapay zekânın "Sıradaki adım `docs/01-project-overview.md`. Taslağını çıkarayım mı?" sorusunun ardından geldi. Aşağıdaki detaylı promptu yapay zekâ taslak olarak yazdı.

## Referans dokümanlar

- Dönem projesi duyurusu
- `README.md`: amaç, roller, modüller, planlanan koleksiyonlar ve ekranlar

## Prompt

### Amaç ve kapsam

PortföyCep için `docs/01-project-overview.md` dosyasını yaz. Doküman, sonraki bütün dokümanların ve promptların dayanacağı üst çerçevedir. Şunları içersin:

- Çözülen problem ve projenin amacı
- Dört rol, her rolün ihtiyacı ve sorumluluğu
- Modüller ve her modülün tek cümlelik görevi
- Kapsam dışı bırakılanlar
- Uçtan uca ana iş akışı
- Ders gereksinimlerinin projede nerede karşılanacağı
- Öğrencinin vermesi gereken açık kararlar

### Kurallar

- Rol, modül ve teknoloji bilgisi `README.md` ile çelişmesin.
- Koleksiyon alanları, ekran ayrıntıları ve yetki matrisi yazılmasın; bunlar 04, 05 ve 06 numaralı dokümanların konusudur.
- Belirsiz noktalar varsayımla kapatılmasın. "Açık kararlar" bölümüne öneriyle birlikte yazılsın.
- Dil Türkçe, anlatım kısa olsun.

### Kabul kriterleri

- Dört rolün hepsi tanımlı.
- README'deki sekiz modülün hepsi var.
- Duyurudaki her zorunlu gereksinimin bir karşılığı var.
- Açık kararların her birinde bir öneri var.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|
| 1 | "ücretsiz yoldan gideceğiz vercel gibi ücretsiz sunucu kullanırız en kotu" | Blaze planı kart istiyor | K4 kararı işlendi. Cloud Storage ve Cloud Messaging README'den çıkarıldı, Vercel yedek seçenek olarak yazıldı |

## Sonuç ve inceleme

- **Üretilen:** `docs/01-project-overview.md` taslağı.
- **İncelemede bulunan:** K4 kararını öğrenci verdi. K1–K3 önerilerine itiraz gelmedi; öğrenci "02ye başla" diyerek sonraki dokümana geçti ve öneriler kabul edilmiş sayıldı.
- **Test:** Yok (doküman).
