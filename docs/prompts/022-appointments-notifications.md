# P-022: Randevular ve bildirimler modülü

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman, Kod, Test |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tamamlandı |
| **Çıktı** | `docs/modules/05-appointments-notifications.md`, randevu ve bildirim kodu, kuralları ve testleri |

## Öğrenci isteği

> planı başlat ve bitene kadar devam et her bir adım bittiğinde commit atacaksın

## Referans dokümanlar

- `docs/07-implementation-plan.md` 3. modül, `docs/modules/05-appointments-notifications.md`
- `docs/02`, `docs/04`, `docs/05`, `docs/06`

## Prompt

### Amaç ve kapsam

`docs/modules/05-appointments-notifications.md` dokümanındaki modülü yaz: veri ve kurallar, randevu ekranları, ilan kapanışı ve devriyle bağlantı, bildirimler.

### Veri modelleri ve koleksiyonlar

`appointments`, `appointment_private`, `appointment_slots`, `notifications`. Alanlar `docs/04` ile aynıdır.

### Ekranlar ve davranışlar

SCR-11, 12, 13, 23; SCR-05'te zil ve yaklaşan randevular; SCR-07'de "Randevu iste".

### İş kuralları

BR-06 – BR-09, BR-13, BR-15, BR-18 ve K51 – K55.

### Yetkilendirme

Modül dokümanı 5. bölüm. Çakışma yalnızca uygulamada değil kuralda da engellenir.

### Hata yönetimi ve validasyon

Saat bu sırada dolduysa açık bir mesaj gösterilir. Bildirim yazılamazsa asıl işlem başarılı sayılır. Saatler cihazın saat diliminden bağımsızdır (AR-23).

### Kodlama standartları

Katmanlar ve klasörler değişmez. Yeni paket eklenmez.

### Beklenen test senaryoları

TS-62 – TS-70.

### Kabul kriterleri

- AC-06 ve AC-11 testlerle gösterilir.
- Dizinler gerçek projede denenir.
- Analiz temiz, bütün testler ve GitHub'daki kural testleri geçer.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** Randevu, saat kilidi ve bildirim modelleri, kuralları ve dizinleri; SCR-11, 12, 13 ve 23; ana sayfada zil ve yaklaşan randevular; ilan kapanınca iptal, devirde taşıma (K52); açık işlem denetiminin randevu bölümü (BR-18).
- **İncelemede bulunan:**
  - Davet belgesinde ofis yöneticisinin hesabı yoktu; bildirim ofise yazılıyor (K56).
  - Danışmanın ve ilanın randevu sorguları gerçek projede dizin hatası verdi: Firestore, durum listesiyle süzülen sorguda dizinleri birleştirmiyor. Üç dizin eklendi.
  - Bildirimden davet sayfası geri dönülemeyecek şekilde açılıyordu; sekmesine geçiliyor.
  - Dar ekranda logo ve menü adı taşıyordu, gün düğmesinde tarih görünmüyordu; düzeltildi.
- **Elle yapılan değişiklik:** Yok.
- **Test:** TS-62 – TS-66 GitHub Actions'ta, TS-67 – TS-70 yerelde geçti. Kurallar gerçek projeye gönderildi. Gerçek hesapla denenmedi.
