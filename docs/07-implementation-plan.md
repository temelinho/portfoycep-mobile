# 07 – Uygulama Planı (1 Ocak 2027)

| | |
|---|---|
| **Hazırlandığı saat** | 17.35 |
| **Prompt** | [P-019](prompts/019-implementation-plan.md) |
| **Durum** | Onaylandı, uygulanıyor |

Amaç, kalan modülleri bugün bitirmek. Modüllerin kapsamı [yol haritasından](00-roadmap.md), ekranları [`05`](05-ui-ux-guidelines.md), koleksiyonları [`04`](04-database-design.md) dokümanından gelir; bu plan yalnızca sırayı, süreyi ve süre yetmezse neyin erteleneceğini belirler.

## 1. Süre hesabı

Süreler commit saatlerinden çıkarıldı. Ofis ve davetler modülü (4B) dokümanından kuralların yayınlanmasına kadar 90 dakika sürdü; bu, adım başına yaklaşık 15 dakikadır. Kalan iş 22 kod adımı, hazırlık ve teslimdir: yaklaşık **5 saat 55 dakika**. Onay beklerken geçen süre buna dahil değildir.

17.45'te başlanırsa iş 23.40'ta biter ve 20 dakika pay kalır. Pay az olduğu için 4. bölümdeki kesme noktaları şimdiden belirlendi.

## 2. Takvim

| Saat | Modül | Ekran | Yeni koleksiyon | Toplam ekran / koleksiyon |
|---|---|---|---|---|
| Şu an | Hesap, ofis, davetler | – | – | 12 / 7 |
| 17.45 – 17.55 | 0. Hazırlık | – | – | 12 / 7 |
| 17.55 – 19.15 | 1. Portföy | SCR-07, 08, 09, 18 | `properties`, `property_features`, `property_images`, `property_private`, `activity_logs` | 16 / 12 |
| 19.15 – 19.45 | 2. Arama ve favoriler | SCR-06, 10 | `favorites` | 18 / 13 |
| 19.45 – 20.40 | 3. Randevular ve bildirimler | SCR-11, 12, 13, 23 | `appointments`, `appointment_slots`, `appointment_private`, `notifications` | 22 / 17 |
| 20.40 – 21.40 | 4. Teklifler | SCR-14, 15 | `offers`, `offer_private`, `offer_events` | 24 / 20 |
| 21.40 – 22.40 | 5. Müşteriler ve talepler | SCR-16, 17, 19, 20, 21, 22 | `customers`, `customer_notes`, `customer_requests` | 30 / 23 |
| 22.40 – 23.00 | 6. Raporlar | SCR-29 | – | 31 / 23 |
| 23.00 – 23.40 | 7. Teslim | – | – | 31 / 23 |

Hocanın en az 15 ekran ve 15 koleksiyon şartı, 3. modül bitince (20.40) sağlanmış olur.

## 3. Adımlar

Her modül kısa bir dokümanla (`docs/modules/`) ve numaralı promptla başlar. Her adım model, güvenlik kuralı, test ve ekranıyla birlikte biter; analiz ve testler geçince commit edilip pushlanır.

### 0. Hazırlık
- Deneme APK'sı arka planda derlenir; Android'e özgü bir sorun varsa gece değil şimdi görülür.

### 1. Portföy (5 adım)
1. İlan modelleri, özellik listesi, `properties` ve alt koleksiyonların kuralları ve dizinleri
2. Mal sahipleri ekranı ve kaydı (FR-PRP-07)
3. İlan formu ve taslak (FR-PRP-01, 02, 04)
4. Fotoğraf ekleme, silme, sıralama, kapak (FR-PRP-03)
5. Portföy listesi, ilan ayrıntısı, durum değiştirme, silme, devir, işlem kaydı (FR-PRP-05, 06, 08 – 11)

### 2. Arama ve favoriler (2 adım)
1. İlan listesi, filtre paneli, sıralama, sayfalama, ilan numarası (FR-SRC-01 – 05)
2. Favoriler ve ana sayfada son ilanlar (FR-SRC-07)

### 3. Randevular ve bildirimler (4 adım)
1. Randevu ve saat kilidi modeli, kuralları (BR-06 – BR-09)
2. Randevu isteme ve randevu listeleri (FR-APT-01, 05 – 07)
3. Onay, ret, iptal, tamamlama ve çakışma uyarısı (FR-APT-02 – 04)
4. Bildirimler, okunmamış sayısı, davet ve devir bildirimleri (FR-NTF-01 – 05)

### 4. Teklifler (4 adım)
1. Teklif modeli, hareket kaydı ve kuralları (BR-10, BR-11)
2. Teklif verme, listeler, ayrıntı ve geçmiş (FR-OFR-01, 04 – 07)
3. Karşı teklif, yeni tutar, geri çekme, ret (FR-OFR-02, 03)
4. Kabul ve ilanın kapanması (BR-12, BR-13); 20 belge okuma sınırı gerçek projede denenir

### 5. Müşteriler ve talepler (5 adım)
1. Müşteri defteri ve notlar (FR-CRM-01)
2. Randevu ve tekliften müşteri ekleme, müşteri ayrıntısı (FR-CRM-02, 03)
3. Talep formu ve Taleplerim (FR-REQ-01, 02, BR-16)
4. Talebe uyan ilanlar, ilana uyan talepler (FR-REQ-03, 04)
5. Uygun ilan yayınlanınca müşteriye bildirim ve BR-18 denetimi

### 6. Raporlar (2 adım)
1. Durum, danışman ve tarih aralığına göre sayılar (FR-RPT-01 – 04)
2. Ofis yöneticisi ve danışman görünümleri

### 7. Teslim
- Sunum için örnek ilan, randevu ve teklifler; betikle tek komutta silinebilir
- Kabul senaryoları AC-01 – AC-12 tek tek kontrol edilir
- Release APK, README, yol haritası ve prompt kayıtlarının son hâli

## 4. Süre yetmezse

| Kontrol saati | Durum | Ne yapılır |
|---|---|---|
| Baştan | – | İsteğe bağlı üç gereksinim bugünün dışında: FR-SRC-06 özellik filtresi, FR-APT-08 uygulamasız müşteriye randevu, FR-RPT-05 son işlemler |
| 21.40 | Teklifler bitmediyse | Müşteri defteri (SCR-16, 17) ertelenir, talepler yapılır |
| 22.40 | Talepler bitmediyse | Raporlar tek ekranda temel sayılarla sınırlanır |
| 23.00 | Her durumda | Yeni özellik başlamaz, teslim adımlarına geçilir |

Hiçbir modül testsiz veya güvenlik kuralı olmadan bitmiş sayılmaz. Ertelenen işler gereksinim dokümanında ve yol haritasında "Bekliyor" olarak kalır.

## 5. Öğrencinin yapacakları

| Ne zaman | İş |
|---|---|
| Başlamadan | Planı onaylamak |
| 19.15 civarı | İkinci bir e-posta adresiyle danışman hesabı açmak; doğrulama e-postası ve davet kabulü denenir |
| Modül sonlarında | Chrome'da kısa deneme; beğenilmeyen yer düzeltme promptu olur |
| 23.00 civarı | APK'yı Android telefona kurup denemek |
| En son | `feature/office` dalının `main` ile birleştirilmesini onaylamak |

Doğrulama e-postası yine gelmezse davet kabulü gerçek hesapla denenemez. Modüller bunu beklemez, sorun ayrıca çözülür.

## 6. Onayın kapsamı (K43)

Çalışma kuralları her adımda onay ister. Bugüne özel olarak plan onayı şunların yerine geçer:

- Modül dokümanlarının ve promptlarının ayrı ayrı onaylanması. Hepsi yine koddan önce yazılır ve commit edilir; öğrenci istediği an durdurabilir.
- Her modülün sonunda, GitHub'daki kural testleri geçtikten sonra güvenlik kurallarının ve dizinlerin gerçek `portfoycep` projesine gönderilmesi.
- Özellik listesinin ve teslimde örnek verilerin aynı projeye yazılması.

Şunlar yine ayrıca sorulur: yeni paket, ücretli servis, veri silme, kuralları gevşeten bir değişiklik ve `main` ile birleştirme.
