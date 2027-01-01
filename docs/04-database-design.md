# 04 – Veritabanı Tasarımı

| | |
|---|---|
| **Durum** | Onaylandı |
| **Prompt** | [P-006](prompts/006-database-design.md) |
| **Dayandığı dokümanlar** | [02 – Fonksiyonel Gereksinimler](02-functional-requirements.md), [03 – Teknik Mimari](03-technical-architecture.md) |

Veritabanı Cloud Firestore'dur. 17 ana koleksiyon ve 6 alt koleksiyon vardır. Model sınıfları, repository'ler, Security Rules ve dizinler bu dokümandan üretilir.

## 1. Tasarım ilkeleri

- **Gizlilik belge sınırıyla sağlanır.** Firestore bir belgenin alanlarını role göre gizleyemez. Herkesin görmemesi gereken bilgi ayrı belgede durur.
- **Tekillik belge kimliğiyle sağlanır.** Security Rules sorgu çalıştıramaz ama bir kimliğin var olup olmadığını bilir.
- **Okuma ucuz, yazma dikkatli.** Liste ekranının ihtiyacı olan alanlar aynı belgede tekrarlanır; tekrarlanan her alanın ne zaman güncelleneceği 6. bölümde yazılıdır.
- **Kimlikler:** `uid`, Firebase Authentication kullanıcı kimliğidir. Aksi yazmıyorsa belge kimliği istemcide üretilen rastgele kimliktir (AR-21).

## 2. Koleksiyonlar

### Ana koleksiyonlar

| Koleksiyon | Belge kimliği | Amaç | İlgili |
|---|---|---|---|
| `users` | `uid` | Hesap, rol ve ofis bağlantısı | FR-AUTH |
| `roles` | Rol adı | Rollerin ve izinlerin merkezi tanımı | FR-AUTH-07 |
| `offices` | Rastgele | Ofis bilgileri | FR-OFF-01, FR-OFF-02 |
| `invitations` | Rastgele | Emlakçı ve mal sahibi davetleri | FR-OFF-03 – 05 |
| `agents` | `uid` | Emlakçının herkese açık kartı ve ilan sayacı | FR-OFF-06, BR-04 |
| `owners` | Rastgele | Mal sahibi kayıtları | FR-PRP-07, FR-PRP-08 |
| `customers` | Aşağıda | Emlakçının müşteri defteri | FR-CRM |
| `properties` | İlan numarası (8 hane) | İlanlar | FR-PRP, FR-SRC |
| `property_features` | Kısa ad (`elevator`) | Seçilebilir ilan özellikleri | FR-PRP-02 |
| `locations` | İl plaka kodu | İl ve ilçe listesi | FR-PRP-02, FR-SRC-02 |
| `appointments` | Rastgele | Yer gösterme randevuları | FR-APT |
| `appointment_slots` | `{agentId}_{saat}` | Emlakçının dolu saatleri, çakışma kilidi | BR-09 |
| `offers` | `{propertyId}_{uid}` | Teklifler | FR-OFR, BR-10 |
| `customer_requests` | `{uid}_{1-5}` | Müşterinin aradığı mülk | FR-REQ, BR-16 |
| `favorites` | `{uid}_{propertyId}` | Favori ilanlar | FR-SRC-07 |
| `notifications` | `{kaynak}_{olay}_{alıcı}` | Uygulama içi bildirimler | FR-NTF |
| `activity_logs` | Rastgele; fiyat ve durum değişikliğinde `{propertyId}_{revision}` | Değiştirilemeyen işlem kaydı | FR-PRP-10, BR-17 |

### Alt koleksiyonlar

| Yol | Amaç | Kim okur |
|---|---|---|
| `properties/{id}/property_images` | Fotoğraflar, belge başına bir tane | İlanı görebilen herkes |
| `properties/{id}/property_private` | Açık adres, mal sahibi iletişimi | İlanın emlakçısı, ofis sahibi |
| `appointments/{id}/appointment_private` | `contact`: müşteri iletişimi, `result`: emlakçı notu | Mal sahibi dışındaki taraflar; `result` yalnızca ofis |
| `offers/{id}/offer_private` | `contact`: müşteri iletişimi | Müşteri, emlakçı, ofis sahibi |
| `offers/{id}/offer_events` | Teklifteki her hareket | Teklifin tarafları |
| `customers/{id}/customer_notes` | Görüşme notları | Emlakçı, ofis sahibi |

README'deki planlanan 16 koleksiyonun tamamı korunmuştur. `property_images` alt koleksiyon olmuştur, çünkü okuma izni bağlı olduğu ilandan gelir. `invitations` ve `appointment_slots` sırasıyla FR-OFF-03 ve BR-09 için eklenmiştir.

## 3. İlişkiler

```mermaid
erDiagram
    roles ||--o{ users : "rolü"
    offices ||--o{ users : "çalışanı"
    offices ||--o{ agents : "emlakçısı"
    offices ||--o{ invitations : "gönderir"
    offices ||--o{ owners : "kaydeder"
    users ||--o| agents : "kartı"
    users |o--o{ owners : "hesabı"
    agents ||--o{ customers : "takip eder"
    customers ||--o{ customer_notes : "notları"
    agents ||--o{ properties : "sorumlusu"
    owners ||--o{ properties : "sahibi"
    locations ||--o{ properties : "konumu"
    property_features }o--o{ properties : "özelliği"
    properties ||--o{ property_images : "fotoğrafları"
    properties ||--|| property_private : "gizli bilgisi"
    properties ||--o{ appointments : "gösterimi"
    properties ||--o{ offers : "teklifleri"
    properties ||--o{ favorites : "favorisi"
    properties ||--o{ activity_logs : "geçmişi"
    users ||--o{ appointments : "müşterisi"
    users ||--o{ offers : "müşterisi"
    users ||--o{ customer_requests : "talebi"
    users ||--o{ favorites : "ekler"
    users ||--o{ notifications : "alır"
    appointments ||--o| appointment_slots : "saati kilitler"
    appointments ||--|{ appointment_private : "iletişim ve not"
    offers ||--|| offer_private : "iletişim"
    offers ||--|{ offer_events : "hareketleri"
```

## 4. Alanlar

`?` işareti alanın boş olabileceğini gösterir. `createdAt` ve `updatedAt` sunucu zamanıdır; değişen koleksiyonların hepsinde bulunur ve tablolarda tekrarlanmaz.

### users

| Alan | Tip | Açıklama |
|---|---|---|
| `fullName`, `email`, `phone` | string | `email` küçük harfle |
| `role` | string | `roles` belge kimliği; kayıtta `customer` |
| `accountType` | string | `office_owner`, `agent` veya `customer`; kayıtta seçilir, değişmez. Geçilebilecek rolü (K32 – K34) ve müşteri işlemlerini (BR-20) sınırlar; tek başına yetki vermez. Alanı olmayan eski belgede tür, roldür (K35) |
| `officeId` | string? | Ofis sahibi ve emlakçıda dolu |
| `ownerIds` | string[] | Bağlı mal sahibi kayıtları; birden fazla ofiste olabilir (BR-02) |
| `invitationId` | string? | Son kabul edilen davet; kurallar rol değişimini bununla doğrular |
| `avatar` | bytes? | En fazla 20 KB |
| `consentAt` | timestamp? | Bilgilendirme onayı (FR-AUTH-09) |

Başkasının `users` belgesi okunamaz. Başkalarına gösterilecek bilgi `agents`, `owners` ve `*_private` belgelerindedir.

### roles

| Alan | Tip | Açıklama |
|---|---|---|
| `name` | string | Türkçe ad |
| `permissions` | string[] | `property.create`, `offer.decide` gibi izinler |

Uygulama menüleri ve Security Rules izinleri aynı belgeden okur. İstemciden yazılamaz. İzin listesi `06` dokümanında tanımlanır.

### offices

| Alan | Tip | Açıklama |
|---|---|---|
| `name`, `phone`, `address` | string | |
| `cityId`, `districtId` | string | |
| `ownerId` | string | Ofis sahibinin `uid` değeri |

### invitations

| Alan | Tip | Açıklama |
|---|---|---|
| `officeId`, `officeName` | string | Davet edilen kişi ofis adını görür |
| `email` | string | Küçük harfle; kabulde oturumdaki doğrulanmış e-posta ile karşılaştırılır |
| `role` | string | `agent` veya `property_owner` |
| `ownerId` | string? | Mal sahibi davetinde bağlanacak `owners` kaydı |
| `status` | string | `pending`, `accepted`, `rejected`, `cancelled` |
| `respondedBy`, `respondedAt` | string?, timestamp? | |

### agents

| Alan | Tip | Açıklama |
|---|---|---|
| `officeId`, `officeName`, `fullName`, `phone` | string | İlan ayrıntısında müşteriye gösterilir |
| `avatar` | bytes? | En fazla 20 KB |
| `status` | string | `active`, `left`; ayrılan emlakçının kartı geçmiş kayıtlar için kalır |
| `openPropertyCount` | int | Taslak, yayında ve pasif ilan sayısı (BR-04) |
| `joinedAt` | timestamp | Şu anki ofise katılma zamanı; kart yeniden etkinleşince yenilenir (K27) |

### owners

| Alan | Tip | Açıklama |
|---|---|---|
| `officeId`, `createdBy` | string | |
| `fullName`, `phone` | string | |
| `userId` | string? | Davet kabul edilince dolar |

### customers

Kimlik, uygulama kullanıcısı için `{agentId}_{uid}`, uygulamayı kullanmayan müşteri için rastgeledir. Böylece aynı kullanıcı aynı emlakçının listesine iki kez eklenmez.

| Alan | Tip | Açıklama |
|---|---|---|
| `officeId`, `agentId` | string | |
| `userId` | string? | Uygulama kullanıcısıysa |
| `fullName`, `phone` | string | |
| `email` | string? | |

`customer_notes`: `text`, `createdBy`, `createdAt`.

### properties

| Alan | Tip | Açıklama |
|---|---|---|
| `officeId`, `agentId`, `ownerId` | string | `ownerId`, `owners` kaydının kimliğidir |
| `status` | string | `draft`, `published`, `passive`, `sold`, `rented` |
| `transactionType` | string | `for_sale`, `for_rent` |
| `propertyType` | string | 5. bölüm |
| `title`, `description` | string | |
| `price` | int | Türk lirası |
| `cityId`, `cityName`, `districtId`, `districtName` | string | |
| `areaM2` | int | |
| `roomLayout` | string? | `3+1`; arsa ve iş yerinde boş |
| `bedroomCount` | int | `3+1` için 3, stüdyo için 0; talep eşleştirmede kullanılır |
| `featureIds` | string[] | `property_features` kimlikleri |
| `coverThumb` | bytes? | Kapak küçük resmi, en fazla 20 KB (AR-26) |
| `imageCount` | int | 0–10 |
| `revision` | int | Fiyat, durum veya emlakçı değişince bir artar; işlem kaydının kimliğinde kullanılır |
| `acceptedOfferId` | string? | Teklifle kapandıysa |
| `publishedAt`, `closedAt` | timestamp? | |

İlan numarası belge kimliğidir: 8 haneli rastgele sayı, var olan bir belgeyle çakışırsa yenisi üretilir. Ayrı sayaç gerekmez ve numarayla arama tek belge okumasıdır.

`property_images/{0-9}`: `data` (bytes, en fazla 200 KB), `order` (int, 0 kapak). Kimlik tek hane olduğu için bir ilanda en fazla 10 fotoğraf olabilir (K44).

`property_private/details`: `address`, `ownerName`, `ownerPhone`, `internalNote?`.

### property_features ve locations

| Koleksiyon | Alanlar |
|---|---|
| `property_features` | `name`, `category` (`interior`, `exterior`, `building`), `order` |
| `locations` | `name`, `districts`: `{id, name}` dizisi |

Hazır veridir, istemciden yazılamaz. İlçeler il belgesinin içindedir; bir il seçimi tek okuma yapar.

### appointments

| Alan | Tip | Açıklama |
|---|---|---|
| `propertyId`, `propertyTitle` | string | |
| `officeId`, `agentId`, `ownerId` | string | İlandan kopyalanır |
| `customerId` | string? | Müşterinin `uid` değeri; uygulamayı kullanmayan müşteride boş |
| `customerRecordId` | string? | FR-APT-08 randevularında `customers` kimliği |
| `startAt` | timestamp | Tam saat (BR-07) |
| `status` | string | `pending`, `approved`, `rejected`, `cancelled`, `completed` |
| `closeReason` | string? | Ret veya iptal gerekçesi; ilan kapandıysa `property_closed` |
| `closedBy` | string? | İptal veya reddeden `uid` |

`appointment_private/contact`: `customerName`, `customerPhone`. `appointment_private/result`: `note`.

### appointment_slots

Kimliğin ikinci parçası, başlangıcın 1 Ocak 1970'ten beri geçen saat sayısıdır.

| Alan | Tip | Açıklama |
|---|---|---|
| `agentId`, `appointmentId` | string | |
| `startAt` | timestamp | |

Kim olduğu bilgisini içermediği için giriş yapmış kullanıcılar okuyabilir; randevu ekranı dolu saatleri kapalı gösterir.

### offers

| Alan | Tip | Açıklama |
|---|---|---|
| `propertyId`, `propertyTitle`, `listPrice` | string, string, int | |
| `officeId`, `agentId`, `ownerId`, `customerId` | string | |
| `status` | string | `pending`, `countered`, `accepted`, `rejected`, `withdrawn` |
| `amount` | int | Geçerli son tutar |
| `eventCount` | int | Son hareketin sıra numarası |
| `closeReason` | string? | Ret nedeni: `agent` veya `property_closed` |
| `closedAt` | timestamp? | |

`offer_events/{sıra}`: `type` (`offer`, `counter`, `approve_counter`, `accept`, `reject`, `withdraw`), `amount`, `actorId`, `actorRole`, `note?`, `createdAt`.

`offer_private/contact`: `customerName`, `customerPhone`.

Bir müşterinin bir ilandaki bütün pazarlığı tek belgedir. Sonuçlanan tekliften sonra yeniden teklif verilirse (K59) aynı belge `pending` olur, ilan fiyatı ve emlakçı güncellenir, geçmiş `offer_events` içinde sürer. Raporlarda bu, tek teklif sayılır.

### customer_requests

| Alan | Tip | Açıklama |
|---|---|---|
| `customerId` | string | |
| `status` | string | `active`, `paused`, `closed` |
| `transactionType`, `propertyType`, `cityId` | string | |
| `cityName` | string | |
| `districtId`, `districtName` | string? | Boşsa bütün ilçeler |
| `minPrice`, `maxPrice`, `minBedrooms` | int | En düşük fiyat ve oda yazılmadıysa 0 |

Ad ve telefon bulunmaz (FR-REQ-04). Kapatılan talebin yeri, müşteri yeni talep açınca yeniden kullanılır.

### favorites

`userId`, `propertyId`, `propertyTitle`, `createdAt`. İlan yayından kalkınca belge okunamaz; ekran bu durumda saklanan başlıkla "İlan yayında değil" gösterir.

### notifications

| Alan | Tip | Açıklama |
|---|---|---|
| `recipientId` | string | `uid`, mal sahibi için `owners`, davet yanıtında `offices` kimliği (K56) |
| `type` | string | `appointment_requested`, `offer_countered` gibi |
| `sourceType`, `sourceId` | string | Dokununca açılacak kayıt |
| `params` | map | `subject` (ilan başlığı veya kişi adı) ve `startAt`, teklifte `amount` |
| `actorId` | string | Bildirimi oluşturan |
| `isRead` | bool | |

Mal sahibi bildirimi `owners` kimliğine yazılır, çünkü teklif veren müşteri mal sahibinin hesabını bilmez. Mal sahibi, `uid` değerine ve kendi `ownerIds` listesine gelen bildirimleri okur. Belge kimliği olaydan üretildiği için aynı olay iki kez bildirilemez.

### activity_logs

`officeId`, `actorId`, `actorName`, `action`, `targetType`, `targetId`, `oldValue`, `newValue`, `note?`, `createdAt`. `action` ilanda değişen alandır: `price`, `status` veya `agentId`. Kimlik `{ilan no}_{revision}` olduğu için her değişikliğin tek kaydı vardır (K45).

## 5. Enum değerleri

| Alan | Değerler |
|---|---|
| `role` | `office_owner` Ofis sahibi · `agent` Emlakçı · `property_owner` Mal sahibi · `customer` Müşteri |
| `properties.status` | `draft` Taslak · `published` Yayında · `passive` Pasif · `sold` Satıldı · `rented` Kiralandı |
| `transactionType` | `for_sale` Satılık · `for_rent` Kiralık |
| `propertyType` | `apartment` Daire · `villa` Villa · `detached` Müstakil ev · `office` Ofis · `shop` Dükkân · `land` Arsa |
| `appointments.status` | `pending` Beklemede · `approved` Onaylandı · `rejected` Reddedildi · `cancelled` İptal edildi · `completed` Tamamlandı |
| `offers.status` | `pending` Beklemede · `countered` Karşı teklif · `accepted` Kabul edildi · `rejected` Reddedildi · `withdrawn` Geri çekildi |
| `customer_requests.status` | `active` Etkin · `paused` Duraklatıldı · `closed` Kapatıldı |
| `invitations.status` | `pending` Beklemede · `accepted` Kabul edildi · `rejected` Reddedildi · `cancelled` İptal edildi |

## 6. Tekrarlanan alanlar

| Alan | Kaynağı | Güncellenmesi |
|---|---|---|
| `appointments` ve `offers` içinde `agentId` | `properties` | İlan devrinde açık kayıtlarda güncellenir, kapanmışlarda eski emlakçı kalır |
| `officeId`, `ownerId` | `properties` | Değişmez; ilanın mal sahibi yalnızca taslakken değiştirilebilir |
| `propertyTitle`, `listPrice` | `properties` | Güncellenmez; işlemin yapıldığı andaki değerdir |
| `cityName`, `districtName` | `locations` | Sabit veri |
| `agents.fullName`, `phone`, `avatar` | `users` | Profil güncellenince aynı toplu yazmada |
| `agents.officeName`, bekleyen `invitations.officeName` | `offices` | Ofis adı değişince ofis sahibi, etkin emlakçı kartlarını ve bekleyen davetleri aynı toplu yazmada günceller (K29) |
| `ownerName`, `ownerPhone` | `owners` | Mal sahibi kaydı düzenlenince açık ilanlarında |
| `customerName`, `customerPhone` | `users` | Güncellenmez; randevu veya teklif anındaki değerdir |

## 7. Birden fazla belge değiştiren işlemler

| İşlem | Birlikte yazılanlar |
|---|---|
| Kayıt | `users` |
| Ofis kurma | `offices`, `users` (rol, ofis) |
| Ofis adı değişikliği | `offices`, etkin `agents`, bekleyen `invitations` |
| Mal sahibi daveti | `owners` (ilk davette), `invitations` (K26) |
| Emlakçı daveti kabulü | `invitations`, `users`, `agents` (oluşturma; eski kart varsa yeniden etkinleştirme, K27) |
| Mal sahibi daveti kabulü | `invitations`, `users` (`ownerIds`), `owners` (`userId`) |
| Emlakçı çıkarma | `users`, `agents` (`left`) |
| Emlakçının profil güncellemesi | `users`, `agents` |
| İlan oluşturma | `properties`, `property_private`, `agents` (sayaç +1) |
| Taslak silme | `properties`, `property_private`, `property_images`, `agents` (sayaç −1) |
| Fiyat veya durum değişikliği | `properties` (`revision` +1), `activity_logs`; kapanış ve yeniden açılışta `agents` sayacı |
| Randevu talebi | `appointments`, `appointment_private` |
| Randevu onayı | `appointments`, `appointment_slots` (oluşturma) |
| Onaylı randevunun iptali | `appointments`, `appointment_slots` (silme) |
| Teklif hareketi | `offers` (`eventCount` +1), `offer_events`; ilk teklifte `offer_private` |
| Teklif kabulü ve ilan kapatma | `properties`, `activity_logs`, `agents`, kabul edilen `offers` ve `offer_events`; hemen ardından tek tek diğer açık `offers`, saati gelmemiş `appointments` ve `appointment_slots` (K52) |
| İlan devri | `properties`, iki `agents` sayacı, `activity_logs`; hemen ardından tek tek açık `offers`, saati gelmemiş `appointments` ve `appointment_slots` (K52) |

Bildirimler asıl işlem başarılı olduktan sonra ayrı yazılır. Bildirim yazılamazsa işlem geri alınmaz.

### Teklif kabulünün ayrıntısı (BR-12)

Security Rules bir toplu yazmada en fazla 20 belge okuma çağrısı yapabilir; önbellekten dönen tekrar okumalar sayılmaz. Kapatılan her teklif için ayrı bir belge okunsaydı, çok teklif alan ilan kapatılamazdı. Bu yüzden (K52):

1. Transaction ilanı kapatır ve teklifi kabul eder; ilan yayında değilse işlem durur.
2. Uygulama ilanın açık tekliflerini ve saati gelmemiş randevularını sorgular ve her birini ayrı transaction ile kapatır. Teklifler `closeReason: property_closed` ile reddedilir; bu redler `offer_events` kaydı oluşturmaz.
3. Yöneten kişi kapanmış ilanın sayfasını açtığında 2. adım yeniden çalışır; yarım kalan iş tamamlanır.

İkinci adımda bağlantı koparsa bir teklif bir süre açık görünebilir. İkinci bir satış yine olamaz: teklif ancak ilan yayındayken kabul edilebilir.

Her kapatma ayrı bir yazma olduğu için 20 çağrı sınırı, ilanın kaç teklifi olursa olsun aşılmaz.

## 8. İş kurallarının garanti edilmesi

| Kural | Yöntem | Backend uygular mı |
|---|---|---|
| BR-01 Tek rol | `users.role` tek değer | Evet |
| BR-02 Birden fazla ofiste mal sahibi | `users.ownerIds` listesi | Evet |
| BR-03 Davet e-postası | Oturumdaki doğrulanmış e-posta ile karşılaştırma | Evet |
| BR-04 İlanı olan emlakçı çıkarılamaz | `agents.openPropertyCount == 0` | Evet |
| BR-05 Yayın koşulları | Zorunlu alanlar, `imageCount`, `ownerId` | Evet; `imageCount` değerini emlakçının uygulaması yazar |
| BR-06, BR-14 Yalnızca yayındaki ilan | İlan belgesinin durumu okunur | Evet |
| BR-07, BR-08 Randevu saati | `startAt` ve `request.time` karşılaştırması | Evet |
| BR-09 Çakışma | `appointment_slots` kimliği | Evet |
| BR-10 Tek açık teklif | `{propertyId}_{uid}` kimliği | Evet |
| BR-11 Sıra | `status` değeri | Evet |
| BR-12, BR-13 Kapanış | Transaction ve ikinci tarama | Kısmen; diğer tekliflerin kapatılması uygulamaya bağlı |
| BR-15 Devir | Transaction, yeni emlakçının kilitleri | Kısmen; açık kayıtların tamamının taşınması uygulamaya bağlı |
| BR-16 En fazla 5 talep | `{uid}_{1-5}` kimliği | Evet |
| BR-17 Değişmez kayıt | Güncelleme ve silme kapalı | Evet |
| BR-19 Kapanan kayıtlar yeniden açılmaz | Durum geçişi kontrolü; reddedilen teklifi yalnızca müşteri, yeni teklif vererek açar | Evet |
| BR-20 Müşteri işlemleri hesap türüne bağlıdır | Oluşturma kuralı `users.accountType` alanına da bakar | Evet |
| BR-18 Açık işlemi olan müşteri rol değiştiremez | Uygulama sorguyla kontrol eder | Hayır; kurallar sorgu çalıştıramaz |

## 9. Sorgular ve dizinler

Firestore tek alanlı dizinleri kendisi oluşturur. Aşağıdakiler `firestore.indexes.json` içinde tanımlanır.

| Sorgu | Dizin |
|---|---|
| Ofisin emlakçıları | `officeId`, `status`, `fullName` |
| Ofisin davetleri | `officeId`, `status`, `createdAt` ↓ |
| Yayındaki ilanlar, en yeni | `status`, *filtre alanı*, `publishedAt` ↓ |
| Yayındaki ilanlar, fiyata göre | `status`, *filtre alanı*, `price` ↑ ve ↓ |
| Emlakçının, ofisin ve mal sahibinin ilanları | `agentId`, `officeId`, `ownerId` ve `status` alanlarının her biri `updatedAt` ↓ ile; Firestore birleştirir |
| Mal sahipleri | `officeId`, `fullName` ve `createdBy`, `fullName` |
| İlan geçmişi | `targetId`, `createdAt` ↓ |
| Randevular (emlakçı, müşteri, ofis, mal sahibi) | *taraf alanı*, `startAt` ↓ ve *taraf alanı*, `status`, `startAt`. `status` bir listeyle süzüldüğünde Firestore dizinleri birleştirmez; ofis, emlakçı ve ilan birleşimleri ayrıca tanımlanır |
| Emlakçının dolu saatleri | `agentId`, `startAt` |
| Teklifler (emlakçı, müşteri, ofis, mal sahibi) | *taraf alanları*, `status`, `updatedAt` ↓ |
| Eşleşen talepler | `status`, `transactionType`, `propertyType`, `cityId`, `minPrice` |
| Bildirimler | `recipientId`, `createdAt` ↓ |
| Ofis işlem kaydı | `officeId`, `createdAt` ↓ |
| Rapor: kapanan ilanlar | `officeId` veya `agentId`, `closedAt` (açık ilanda boştur) |
| Rapor: tamamlanan randevular | `officeId` veya `agentId`, `status`, `startAt` |
| Rapor: teklifler | `officeId` veya `agentId`, `createdAt` |

- *Filtre alanı* için `transactionType`, `propertyType`, `cityId`, `districtId` ve `roomLayout` başına bir dizin tanımlanır. Eşitlik filtreleri birlikte kullanıldığında Firestore bu dizinleri birleştirir; her kombinasyon için ayrı dizin gerekmez.
- En küçük alan ve "en yeni" sıralamasındaki fiyat aralığı için dizin yoktur; uygulama uygun olmayan ilanları eler ve sonraki sayfayı okur (K48). Emülatör eksik dizini bildirmez; dizinler gerçek projede denenir.
- Eşleşen taleplerde üst fiyat, ilçe ve oda koşulu sonuçlar üzerinde uygulamada kontrol edilir.
- `avatar`, `coverThumb`, `data`, `description` ve `note` alanlarının otomatik dizini kapatılır. Bu alanlarla sorgu yapılmaz; dizin yalnızca depolama harcar.

## 10. Silme davranışı

| Kayıt | Davranış |
|---|---|
| Taslak ilan | Alt belgeleriyle birlikte kalıcı silinir |
| Yayınlanmış ilan | Silinmez, pasife çekilir (FR-PRP-06) |
| Favori, bildirim | Sahibi kalıcı siler |
| Randevu, teklif, talep, davet | Silinmez, durumu değişir |
| Emlakçı | Kartı `left` olur, kapanmış işlemlerde adı görünür |
| İşlem kaydı | Silinemez |

Firestore ana belge silinince alt koleksiyonları silmez; uygulama önce alt belgeleri aynı toplu yazmaya ekler.

## 11. Boyut ve kota

| Kalem | En fazla |
|---|---|
| İlan belgesi | Yaklaşık 25 KB |
| 10 fotoğraf | 2 MB |
| 20 ilanlık liste sayfası | 20 okuma, yaklaşık 500 KB |
| 1 GiB ücretsiz depolama | Her birinde 10 fotoğraf olan yaklaşık 500 ilan |

Demo verisi 30–50 ilan olarak planlanır ve kotanın onda birinden azını kullanır.

## 12. Başlangıç verisi

| Koleksiyon | İçerik | Yöntem |
|---|---|---|
| `roles` | 4 rol ve izinleri | Kurulum betiği |
| `property_features` | Yaklaşık 20 özellik | Kurulum betiği |
| `locations` | 81 il ve ilçeleri | Kurulum betiği |
| Demo ofis, kullanıcı ve ilanlar | Sunum için | Ayrı demo betiği, teslim aşamasında |

Betikler emülatörde ve gerçek projede aynı verileri oluşturur. Gerçek projede çalıştırmak için gereken servis hesabı anahtarı repoya konmaz (AR-28).

## 13. Bu dokümanda alınan yeni kararlar

Hepsi 2026-12-22 tarihinde kabul edildi.

| No | Karar | Gerekçe |
|---|---|---|
| K12 | İzinler `roles` koleksiyonunda tutulur; uygulama ve Security Rules oradan okur | Rol ve yetki tek merkezden yönetilir; istek başına bir ek okuma yapar |
| K13 | Müşterinin bir ilandaki pazarlığı tek teklif belgesidir, raporda bir kez sayılır | Tek açık teklif kuralı backend'de garanti edilir, geçmiş bir arada kalır |
| K14 | Emlakçının dolu saatleri, kimin randevusu olduğu gizlenerek müşterilere gösterilir | Müşteri boşuna talep göndermez |
| K15 | BR-04 yalnızca taslak, yayında ve pasif ilanları kapsar | Satılmış ilanın devri emlakçının rapordaki geçmişini bozardı |
