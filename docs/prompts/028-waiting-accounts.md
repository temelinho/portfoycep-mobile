# P-028: Ofise katılmamış hesapların yetkisi

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman ve kod |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tamamlandı |
| **Çıktı** | `firestore.rules`, `rules_test/`, `lib/`, `test/`, `docs/` |

## Öğrenci isteği

> 2yi düzelt

Sohbette listelenen ikinci mantık hatası: "Davet bekleyen emlakçı, müşteri gibi randevu alıp teklif verebiliyor."

## Referans dokümanlar

- `docs/02-functional-requirements.md` (BR-01, BR-20)
- `docs/05-ui-ux-guidelines.md` (alt menü)
- `docs/06-authentication-authorization.md` (2. ve 3. bölüm)
- `docs/modules/02-office-invitations.md` (K32 – K35, K73)

## Prompt

### Amaç ve kapsam

Her hesap müşteri rolüyle başladığı için ofise katılmamış emlakçı müşterinin bütün izinlerini alıyor. Bunu hem backend'de hem ekranda kapat.

### Veri modelleri ve koleksiyonlar

Yeni alan yoktur. `users.accountType` kullanılır; alanı olmayan eski hesapta tür, roldür (K35).

### Ekranlar ve davranışlar

Rolü müşteri, türü emlakçı veya ofis yöneticisi olan hesapta:

- Alt menü: Ana sayfa, Ara, Profil.
- Emlakçının ana sayfası: doğrulama bandı, davet bandı veya "davet bekleniyor" kartı, son ilanlar. Randevu, teklif ve talep bölümü yoktur.
- İlan ayrıntısında favori, "Randevu al" ve "Teklif ver" yoktur.
- Favoriler, randevu formu ve talep adresleri ana sayfaya döner ve "Bu sayfaya erişiminiz yok." yazar.

### İş kuralları

- **K73, BR-20** Favori, randevu, teklif ve talep yalnızca müşteri hesabıyla oluşturulur. Ofisten çıkarılan emlakçı için de geçerlidir.
- Önceden açılmış kayıt varsa kişi onu iptal edebilir veya geri çekebilir; yarım iş kimseyi davet kabulünde kilitlemez.

### Yetkilendirme

Security Rules, favori, randevu, teklif ve talep oluştururken izne ek olarak hesap türünü arar. Hiçbir kural gevşemez. Ek belge okuması yoktur; kullanıcı belgesi zaten okunuyor.

### Hata yönetimi ve validasyon

Yeni hata mesajı yoktur.

### Diğer modüllerle ilişkiler

Arama, favori, randevu, teklif ve talep modüllerinin oluşturma kuralları etkilenir.

### Kodlama standartları

Koşul tek yerde yazılır: uygulamada `AppUser.isCustomer`, kurallarda `isCustomerAccount()`.

### Beklenen test senaryoları

- **TS-91** (kural): emlakçı ve yönetici türündeki hesap favori, randevu, teklif, talep oluşturamaz; müşteri hesabı ve türü yazılmamış eski hesap oluşturabilir; açık teklif geri çekilebilir.
- **TS-92** (uygulama): izinler ve yönlendirme hesap türüne uyar.
- **TS-93** (ekran): bekleyen hesabın menüsü, ana sayfası ve ilan ayrıntısı.

### Kabul kriterleri

- Ofise katılmamış emlakçı, uygulama dışından istek gönderse bile randevu veya teklif oluşturamaz.
- Daveti kabul edince emlakçı yetkilerini eskisi gibi alır.
- Müşteri hesabında hiçbir şey değişmez.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** Kurallarda `isCustomerAccount()`, uygulamada `AppUser.isCustomer`; menü, ana sayfa, ilan ayrıntısı, izinler ve yönlendirme buna bakar.
- **İncelemede bulunan:** Ofisteki emlakçının `appointment.create` izni olduğu için, uygulama dışından kendini müşteri yazarak randevu oluşturabiliyordu. Aynı koşul bunu da kapattı.
- **Elle yapılan değişiklik:** Yok.
- **Test:** `dart analyze` uyarısız, bütün uygulama testleri geçti. TS-91 dahil bütün kural testleri GitHub Actions'ta geçti (`8eb7fa6`).
- **Öğrenci isteği:** "Kuralları gönder"
- **Gerçek projeye gönderme (2027-01-01):** `8eb7fa6` commit'indeki kurallar `portfoycep` projesine gönderildi. Yürürlükteki metin geri okundu, dosyayla aynı. Oturumsuz altı okuma isteği reddedildi (403).
- **Denenmeyen:** Davet bekleyen gerçek bir emlakçı hesabı.
