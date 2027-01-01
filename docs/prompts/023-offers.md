# P-023: Teklifler modülü

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman, Kod, Test |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tamamlandı |
| **Çıktı** | `docs/modules/06-offers.md`, teklif kodu, kuralları ve testleri |

## Öğrenci isteği

> planı başlat ve bitene kadar devam et her bir adım bittiğinde commit atacaksın

## Referans dokümanlar

- `docs/07-implementation-plan.md` 4. modül, `docs/modules/06-offers.md`
- `docs/02`, `docs/04`, `docs/05`, `docs/06`

## Prompt

### Amaç ve kapsam

`docs/modules/06-offers.md` dokümanındaki modülü yaz: veri ve kurallar, teklif verme, pazarlık, kabulle ilanın kapanması.

### Veri modelleri ve koleksiyonlar

`offers`, `offer_private`, `offer_events`. Alanlar `docs/04` ile aynıdır.

### Ekranlar ve davranışlar

SCR-14, SCR-15; SCR-07'de "Teklif ver" ve "Teklifimi gör"; SCR-05'te açık teklifler.

### İş kuralları

BR-10 – BR-15, BR-18, BR-19 ve K52, K57 – K60.

### Yetkilendirme

Modül dokümanı 5. bölüm. Sıra kontrolü yalnızca uygulamada değil kuralda da yapılır.

### Hata yönetimi ve validasyon

Arada yeni hareket olduysa kullanıcıdan sayfayı yenilemesi istenir. Tutar 1 TL ile 1 milyar TL arasında tam sayıdır. Bildirim yazılamazsa işlem başarılı sayılır.

### Kodlama standartları

Katmanlar ve klasörler değişmez. Yeni paket eklenmez.

### Beklenen test senaryoları

TS-71 – TS-79.

### Kabul kriterleri

- AC-07, AC-08, AC-09 ve AC-11 testlerle gösterilir.
- Kabul, kuralların 20 belge okuma sınırında kalır.
- Dizinler gerçek projede denenir.
- Analiz temiz, bütün testler ve GitHub'daki kural testleri geçer.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** Teklif, hareket ve iletişim belgeleri, kuralları ve dizinleri; SCR-14 ve SCR-15; ilan sayfasında teklif verme; ana sayfada açık teklifler; kabulle ilanın, kalan tekliflerin ve randevuların kapanması.
- **İncelemede bulunan:**
  - "Geri çek" ve "Reddet" altta üçüncü düğme olarak sığmadı, üst çubuktaki menüye alındı.
  - İlan kapanınca randevu ve teklif sayfasındaki ilan bağlantısı hata sayfasına gidiyordu; kapatılıyor ve "İlan yayında değil" yazıyor.
- **Elle yapılan değişiklik:** Yok.
- **Test:** TS-71 – TS-75 GitHub Actions'ta, TS-76 – TS-79 yerelde geçti. Kabuldeki 20 belge okuma sınırı, aynı sınırı uygulayan emülatörde doğrulandı; gerçek hesapla denenmedi.
