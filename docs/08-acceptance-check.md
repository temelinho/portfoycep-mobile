# 08 – Kabul Kontrolü

| | |
|---|---|
| **Son güncelleme** | 2027-01-01 |
| **Prompt** | [P-026](prompts/026-delivery.md) |

[`02`](02-functional-requirements.md) içindeki on iki kabul senaryosunun hangi testle kanıtlandığı. "Kural" testleri GitHub Actions'ta Firestore emülatöründe, "Uygulama" testleri aynı yerde ve geliştirme bilgisayarında çalışır.

## 1. Senaryolar

| No | Beklenen sonuç | Kural testi (`rules_test/`) | Uygulama testi (`test/`) | Sonuç |
|---|---|---|---|---|
| AC-01 | Kayıttan sonra ana sayfa açılır | `users.test.js` | `auth_screens_test.dart`, TS-07 | Geçti |
| AC-02 | Rolünü değiştiren istek reddedilir | `users.test.js`, TS-04 | – | Geçti |
| AC-03 | Daveti kabul eden danışman olur | `acceptance.test.js`, TS-40 | `invitation_answer_test.dart` | Geçti |
| AC-04 | Fotoğrafsız ilan yayına alınamaz | `properties.test.js` | `property_form_test.dart` | Geçti |
| AC-05 | Başkasının ilanını güncelleyen istek reddedilir | `properties.test.js` | – | Geçti |
| AC-06 | Aynı saate ikinci onay verilmez, çakışma yazılır | `appointments.test.js` | `appointment_repository_test.dart`, `appointment_test.dart` | Geçti |
| AC-07 | Kabul ilanı kapatır, diğer teklifler reddedilir | `offers.test.js` | `offer_repository_test.dart`, `offer_test.dart` (BR-12) | Geçti |
| AC-08 | Başka müşterinin teklifi okunamaz | `offers.test.js` | – | Geçti |
| AC-09 | Mal sahibi kabul edemez, düğmeyi görmez | `offers.test.js` | `offer_test.dart`, TS-78 | Geçti |
| AC-10 | Uyan ilan yayınlanınca müşteriye bildirim gider | `customers.test.js` | `request_test.dart` | Geçti |
| AC-11 | Başka ofisin teklif ve randevusu okunamaz | `offers.test.js`, `appointments.test.js`, `reports.test.js` | – | Geçti |
| AC-12 | Açık ilanı olan danışman ofisten çıkarılamaz | `agent_removal.test.js` | `agent_screens_test.dart`, TS-34 | Geçti |

## 2. Otomatik testlerin göstermediği

Aşağıdakiler gerçek hesap veya gerçek cihaz ister. Denenene kadar "çalışıyor" denmez.

| Deneme | Nasıl yapılır | Durum |
|---|---|---|
| Doğrulama e-postası | İkinci bir e-posta adresiyle danışman hesabı açılır; gelen bağlantı açılır | Bekliyor; ilk denemede e-posta ulaşmadı |
| Davet kabulü | Ofis bu adresi davet eder, danışman kabul eder | Bekliyor; doğrulanmış e-posta ister (BR-03) |
| Giriş yapılmış ekranlar | Ofis hesabıyla Chrome'da portföy, randevu, teklif, müşteri ve rapor ekranları gezilir | Bekliyor |
| Android | APK telefona kurulur; giriş, fotoğraf seçme, geri tuşu ve çıkış denenir | Bekliyor |
