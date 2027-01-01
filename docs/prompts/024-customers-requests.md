# P-024: Müşteriler ve talepler modülü

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman, Kod, Test |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tamamlandı |
| **Çıktı** | `docs/modules/07-customers-requests.md`, müşteri ve talep kodu, kuralları ve testleri |

## Öğrenci isteği

> planı başlat ve bitene kadar devam et her bir adım bittiğinde commit atacaksın

## Referans dokümanlar

- `docs/07-implementation-plan.md` 5. modül, `docs/modules/07-customers-requests.md`
- `docs/02`, `docs/04`, `docs/05`, `docs/06`

## Prompt

### Amaç ve kapsam

`docs/modules/07-customers-requests.md` dokümanındaki modülü yaz: müşteri defteri, müşteri talepleri, eşleştirme ve uyan ilan bildirimi.

### Veri modelleri ve koleksiyonlar

`customers`, `customer_notes`, `customer_requests`. Alanlar `docs/04` ile aynıdır.

### Ekranlar ve davranışlar

SCR-16, 17, 19 – 22; SCR-12 ve SCR-15'te "Müşterilerime ekle"; ana sayfada bağlantılar.

### İş kuralları

BR-16, BR-18 ve K61 – K66.

### Yetkilendirme

Modül dokümanı 5. bölüm. Danışman, talep sahibinin adını ve telefonunu hiçbir belgeden okuyamaz (FR-REQ-04).

### Hata yönetimi ve validasyon

Beş talep doluysa açık bir mesaj gösterilir. Bildirim yazılamazsa ilan yine yayına alınmış sayılır.

### Kodlama standartları

Katmanlar ve klasörler değişmez. Yeni paket eklenmez.

### Beklenen test senaryoları

TS-80 – TS-87.

### Kabul kriterleri

- AC-10 testlerle gösterilir.
- Dizinler gerçek projede denenir.
- Analiz temiz, bütün testler ve GitHub'daki kural testleri geçer.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** Müşteri defteri ve notları, randevu ve tekliften müşteri ekleme, talepler, iki yönlü eşleştirme, uyan ilan bildirimi, kuralları ve dizinleri; BR-18 denetimine açık talepler eklendi.
- **İncelemede bulunan:** Birden çok talebi aynı ilana uyan müşteriye birden çok bildirim gidecekti; müşteri başına teke indirildi (K65).
- **Elle yapılan değişiklik:** Yok.
- **Test:** TS-80 – TS-82 GitHub Actions'ta, TS-83 – TS-87 yerelde geçti. Ekranlar örnek verili görüntülerle açık ve koyu temada incelendi; gerçek hesapla denenmedi.
