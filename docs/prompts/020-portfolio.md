# P-020: Portföy modülü

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman, Kod, Test |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tamamlandı |
| **Çıktı** | `docs/modules/03-portfolio.md`, ilan, mal sahibi ve fotoğraf kodu, kuralları ve testleri |

## Öğrenci isteği

> planı başlat ve bitene kadar devam et her bir adım bittiğinde commit atacaksın

## Referans dokümanlar

- `docs/07-implementation-plan.md` 1. modül, `docs/modules/03-portfolio.md`
- `docs/02`, `docs/04`, `docs/05`, `docs/06`

## Prompt

### Amaç ve kapsam

`docs/modules/03-portfolio.md` dokümanındaki portföy modülünü beş adımda yaz: veri ve kurallar, mal sahipleri, ilan formu, fotoğraflar, portföy ve ayrıntı. Her adım kendi testleriyle biter ve ayrı commit edilir.

### Veri modelleri ve koleksiyonlar

`properties`, `property_images`, `property_private`, `property_features`, `activity_logs`, `owners`; sayaç için `agents`. Alanlar `docs/04` ile aynıdır.

### Ekranlar ve davranışlar

SCR-07, 08, 09, 18 ve ana sayfadaki ilan sayıları. Yükleniyor, boş, hata ve çevrimdışı durumları ortak bileşenlerle gösterilir.

### İş kuralları

BR-04, BR-05, BR-17 ve K44 – K47. BR-12, BR-13 ve BR-15'in randevu ve teklif tarafı kendi modüllerinde eklenir.

### Yetkilendirme

`docs/modules/03-portfolio.md` 6. bölüm. Her güncelleme yolu ayrı bir kuraldır ve değişebilecek alanları sayar (AU-01, AU-07).

### Hata yönetimi ve validasyon

Sınırlar `docs/02` 11. bölümden, hem formda hem kuralda. Sunucu hatası formdaki bilgileri silmez. Aynı ilan, yeniden denemede ikinci kez oluşmaz (AR-21).

### Diğer modüllerle ilişkiler

İlan kartı ve ayrıntısı arama, favori, randevu ve teklif modüllerinde yeniden kullanılır.

### Kodlama standartları

Katmanlar ve klasörler değişmez. Yeni paket eklenmez.

### Beklenen test senaryoları

TS-46 – TS-56.

### Kabul kriterleri

- AC-04 ve AC-05 testlerle gösterilir.
- Analiz temiz, bütün testler ve GitHub'daki kural testleri geçer.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** İlan, fotoğraf, mal sahibi, özellik ve işlem kaydı modelleri; kuralları ve dizinleri; SCR-07, 08, 09 ve 18; ana sayfada ilan sayıları; danışman sayfasından ilanlarına geçiş.
- **İncelemede bulunan:**
  - Yayından kalkmış ilanda "yetkiniz yok" yazıyordu; "Bu ilan artık yayında değil" yapıldı.
  - Danışmanın ilanları sayfasında sekme değişince geri tuşu danışmana dönmüyordu; sekme adresten çıkarıldı.
  - Özelliği olmayan grubun başlığı boş duruyordu; gösterilmiyor.
  - `64f60c6` analiz hatasıyla gönderildi, bir sonraki committe düzeltildi. Bundan sonra temiz kontrol olmadan commit atılmıyor.
- **Elle yapılan değişiklik:** Yok.
- **Test:** TS-46 – TS-52 GitHub Actions'ta, TS-53 – TS-56 yerelde geçti. Kurallar, dizinler ve 20 özellik gerçek projeye gönderildi. Gerçek hesapla denenmedi.
