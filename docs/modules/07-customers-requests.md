# Modül 07 – Müşteriler ve talepler

| | |
|---|---|
| **Durum** | Onaylandı (plan onayı, K43) |
| **Prompt** | [P-024](../prompts/024-customers-requests.md) |
| **Aşama** | 9 ([yol haritası](../00-roadmap.md)) |
| **Dayandığı dokümanlar** | [02](../02-functional-requirements.md) 6. ve 9. bölüm, [04](../04-database-design.md), [05](../05-ui-ux-guidelines.md) SCR-16, 17, 19 – 22, [06](../06-authentication-authorization.md) |

Danışman müşterilerinin defterini tutar. Müşteri aradığı mülkü talep olarak yazar; uyan ilan yayına alınınca bildirim alır.

## 1. Gereksinimler

| Gereksinim | Nerede karşılanır |
|---|---|
| FR-CRM-01 Kayıt ve not | SCR-16, SCR-17 |
| FR-CRM-02 Uygulama kullanıcısını ekleme | SCR-12, SCR-15 |
| FR-CRM-03 Randevu ve teklifleri | SCR-17 |
| FR-REQ-01, 02 Talep, BR-16 | SCR-19, SCR-20 |
| FR-REQ-03 Uyan ilanlar | SCR-21 |
| FR-REQ-04 Uyan talepler | SCR-22 |
| FR-NTF-01, AC-10 Uyan ilan bildirimi | İlanı yayına alma |
| BR-18 Açık talep varken ofis kurulmaz, davet kabul edilmez | Ofis kurma, davetler |

## 2. Kararlar

| No | Karar | Gerekçe |
|---|---|---|
| K61 | Uygulama kullanıcısı olan müşteri yalnızca randevu veya teklif sayfasından eklenir; adı ve telefonu oradaki iletişim belgesinden gelir | Danışman kullanıcı arayamaz, yalnızca kendisine başvuranı ekler |
| K62 | Talepte en yüksek fiyat zorunlu, en düşük fiyat ve ilçe isteğe bağlıdır; oda sayısı "en az" olarak seçilir | Az alanla talep açılır, eşleştirme sorgusu yine çalışır |
| K63 | Talepte il ve ilçe adı da saklanır | Liste, il belgelerini okumadan gösterilir; ad sabit veridir |
| K64 | Kapatılan talep listede görünmez, yeri sonraki taleple kullanılır | BR-16 sınırı belge kimliğiyle sağlanır (`{uid}_{1-5}`) |
| K65 | Uyan ilan bildirimi, bir ilan için bir müşteriye tek bildirim olarak gider; ilan pasiften dönünce aynı talep için yinelenmez. Bir yayında en fazla 50 talebe bakılır | Aynı ilan için tekrar tekrar bildirim gelmez, yazma kotası korunur |
| K66 | Etkin talepleri ofis yöneticisi de okuyabilir, ama SCR-22 yalnızca danışmandadır | Yönetici de ilanı yayına alabilir; bildirimi onun uygulaması yazar |

## 3. Akışlar

### Talep

| İşlem | Önce | Sonra |
|---|---|---|
| Talep oluştur | Yer boş veya Kapatıldı | Etkin |
| Düzenle | Etkin, Duraklatıldı | Aynı |
| Duraklat, etkinleştir | Etkin ↔ Duraklatıldı | |
| Kapat | Etkin, Duraklatıldı | Kapatıldı |

Beş yerin hepsi doluysa form açıklar ve kaydetmez (BR-16).

### Eşleştirme

Talep ile ilanın işlem türü, mülk türü ve ili aynıdır; ilan fiyatı aralıktadır; ilçe seçildiyse aynıdır; ilanın oda sayısı istenenden az değildir. SCR-21, SCR-22 ve bildirim aynı koşulu kullanır.

### Uyan ilan bildirimi

İlan yayına alınınca uygulama uyan etkin talepleri okur ve her müşteriye `request_matched` bildirimi yazar. Kimlik `{ilan no}_request_matched{talep sırası}_{uid}` olduğu için kural talebi bulup koşulu kendisi de denetler.

## 4. Ekranlar

| Ekran | Rol | İçerik |
|---|---|---|
| SCR-16 Müşteriler | OS, ED | Ada göre liste; ED ekler |
| SCR-17 Müşteri ayrıntısı | OS, ED | İletişim, notlar, randevular, teklifler; ED düzenler, not ekler ve siler |
| SCR-12, SCR-15 | ED | "Müşterilerime ekle" veya "Müşteri kaydını aç" |
| SCR-19 Taleplerim | MÜ | Talepler ve durumları; düzenle, duraklat, kapat |
| SCR-20 Talep formu | MÜ | İşlem türü, mülk türü, il, ilçe, fiyat aralığı, en az oda |
| SCR-21 Talebe uyan ilanlar | MÜ | İlan kartları |
| SCR-22 İlana uyan talepler | ED | Ölçütler; ad ve telefon yoktur |

SCR-16 ve SCR-19 ana sayfadan, SCR-22 ilan ayrıntısından açılır.

## 5. Yetkilendirme

| İşlem | Kural |
|---|---|
| Müşteri kaydı | Danışman kendi ofisinde, kendi adına ekler ve günceller; ofis yöneticisi okur; silinmez |
| Kayıt kimliği | Uygulama kullanıcısında `{agentId}_{uid}`, diğerinde rastgele |
| Not | Danışman kendi müşterisine ekler ve siler; değiştirilemez |
| Talep | Müşteri kendi kimliğiyle başlayan beş yerden birine yazar; kapatılmış talep ancak yeni talep olarak açılır |
| Etkin talepleri okuma | `request.match` veya `property.update` izni; duraklatılmış ve kapatılmış talebi yalnızca sahibi okur |
| Bildirim | İlanı yöneten kişi yazar; talep etkin ve ilan koşula uygundur |

## 6. Testler

| No | Senaryo | Tür |
|---|---|---|
| TS-80 | Müşteri kaydı ve notlar; başka danışman, başka ofis, sahte kimlik reddedilir | Kural |
| TS-81 | Talep oluşturma, altıncı talep, başkası adına, geçersiz aralık; okuma sınırları | Kural |
| TS-82 | Uyan ilan bildirimi; uymayan, duraklatılmış talep ve yayında olmayan ilan reddedilir | Kural |
| TS-83 | Repository işlemleri, boş yer seçimi, eşleştirme | Dart |
| TS-84 | Müşteri listesi, ayrıntısı ve notlar | Ekran |
| TS-85 | Randevu ve tekliften müşteri ekleme | Ekran |
| TS-86 | Talep formu ve Taleplerim | Ekran |
| TS-87 | Uyan ilanlar, uyan talepler, yayında bildirim (AC-10), BR-18 | Ekran |
