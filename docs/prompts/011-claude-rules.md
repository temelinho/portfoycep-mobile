# P-011: Yapay zekâ çalışma kuralları

| | |
|---|---|
| **Tarih** | 2026-12-26 |
| **Aşama** | Doküman |
| **Araç** | Claude (Claude Opus 5.6), sesli görüşme |
| **Durum** | Taslak |
| **Çıktı** | `CLAUDE.md` |

## Öğrenci isteği

> Tamam, o zaman şöyle yapalım. Her iki dosyanın Cloud Markdown dosyalarına bu kuralların hepsini, bu gördüğümüz bütün kuralları ilgili klasöre uyacak şekilde yaz.

> Yazıldıktan sonra ikisini de klasöre koy. İlgili klasörlere. Ve bunları GitHub'a pushla. Main'de olmayan dalları da main'i onlara eşitle.

İstekler konuşmadan yazıya döküldüğü gibi aktarıldı. "Cloud Markdown" ile `CLAUDE.md` kastedildi. "Her iki" ifadesi bu projeyi ve öğrencinin diğer dönem projesini anlatır.

## Referans dokümanlar

- Dönem projesi duyurusu
- `CONTRIBUTING.md`, `docs/00-roadmap.md`, `docs/03-technical-architecture.md`, `docs/prompts/README.md`

## Prompt

Ayrı bir detaylı prompt yazılmadı. Yapay zekâ, isteği ve aynı görüşmede konuşulan şu kuralları temel aldı:

- Uygulama tek komutla üretilmez; hoca bunun bir süreç olmasını istiyor.
- Her adım onaylanır, bitince hemen commit edilir.
- Klasör yapısı duyurudaki örnekle aynı kalır; ders içi lab ödevindeki presentation/domain/persistence düzeni kullanılmaz.
- Hata olunca test silinmez, iki denemede çözülmeyen hatada durulup sorulur.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** `CLAUDE.md`: okunacak dokümanlar, süreç, mimari sınırlar, ders şartları, commit ve hata kuralları. `main` dalı `feature/setup` ile eşitlendi.
- **İncelemede bulunan:** Öğrenci içeriği henüz incelemedi.
- **Prompttan sapma:** `CLAUDE.md` commit'i (`6883283`) bu kayıttan önce atıldığı için `Prompt: P-011` satırını taşımıyor.
- **Eksik kalan:** Yapay zekânın GitHub yetkisi olmadığı için push yapılamadı, öğrenciye bırakıldı.
- **Test:** Yok (doküman).
