# P-016: Hesap türleri

| | |
|---|---|
| **Tarih** | 2026-12-31 |
| **Aşama** | Doküman ve kod |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Kod bitti, kurallar yayında; gerçek kayıtla deneme bekliyor |
| **Çıktı** | `docs/`, `lib/`, `firestore.rules`, `rules_test/`, `test/`, `tool/seed/demo.js` |

## Öğrenci isteği

> 1. danısanın maili de olsun ofiste ayrıca ofis hesabı olan kişi sadece ofis olarak yonetsin giriş ve kayıtta da yazsın ofisi olan kişi sadece ofis yonteıcısı olsun diğeri de sadece danısan olsun
> 2. promptları kaydediyor musun

İstek üç parçaya ayrıldı:

| Parça | Nerede |
|---|---|
| Danışmanın e-postası ofiste görünsün | [P-015](015-office-invitations-code.md), düzeltme 2 |
| Hesap ya ofis yöneticisi ya danışman olsun; kayıtta ve girişte yazsın | Bu prompt |
| Promptlar kaydediliyor mu | Evet, bu klasörde; soru olduğu için ayrı iş açılmadı |

## Referans dokümanlar

- `docs/02-functional-requirements.md`: FR-AUTH-01, FR-OFF-01, FR-OFF-04, BR-01, BR-03
- `docs/04-database-design.md`: `users`
- `docs/06-authentication-authorization.md`: 2. bölüm, AU-01
- `docs/modules/01-account-session.md`, `docs/modules/02-office-invitations.md`

## Prompt

### Amaç ve kapsam

Bugün herkes müşteri olarak kaydoluyor, sonra ofis kurabiliyor veya danışman davetini kabul edebiliyor. Bir hesabın aynı anda tek rolü var (BR-01), ama kayıt olan kişi hangi yoldan gideceğini görmüyor. Kullanıcı hesabının türünü kayıtta seçsin ve hesap yalnızca o yolda ilerleyebilsin.

Kapsam dışı: hesap türünü sonradan değiştirme, ofisi devretme, bir ofiste birden fazla yönetici.

### Veri modelleri ve koleksiyonlar

`users` belgesine `accountType` alanı eklenir. Kayıtta yazılır, sonra değişmez.

| Değer | Kayıttaki adı | Yapabildiği |
|---|---|---|
| `office_owner` | Ofis yöneticisi | Yalnızca ofis kurar ve yönetir |
| `agent` | Emlak danışmanı | Yalnızca danışman davetini kabul eder |
| `customer` | Müşteri veya mal sahibi | İlanlara bakar; mal sahibi davetini kabul edebilir |

`role` alanı aynı kalır ve yetkiyi yine o belirler. `accountType` yetki vermez, yalnızca hangi role geçilebileceğini sınırlar. Alanı olmayan eski hesaplarda tür, bugünkü roldür.

### Ekranlar ve davranışlar

| Ekran | Değişiklik |
|---|---|
| Kayıt | En üstte "Hesap türü" seçimi. Seçim zorunludur, önceden seçili gelmez. Her seçeneğin altında bir cümle açıklama ve "Bu seçim sonradan değiştirilemez." yazar. |
| Kaydı tamamlama | Aynı seçim burada da vardır |
| Giriş | "Ofis yöneticisi, danışman ve müşteri aynı yerden giriş yapar. Hesabınızın türüne göre sayfanız açılır." Seçim istenmez, çünkü hesabın türü bellidir. |
| Ana sayfa, ofisi olmayan yönetici | Yalnızca "Ofis kur" |
| Ana sayfa, ofisi olmayan danışman | "Ofisinizden davet bekleniyor" açıklaması ve gelen davetler |
| Ana sayfa, müşteri | "Ofis kur" görünmez |
| Gelen davetler | Hesap türüne uymayan davetin "Kabul et" düğmesi kapalıdır, nedeni yazar; davet reddedilebilir |
| Bütün ekranlar | "Ofis sahibi" yazısı "Ofis yöneticisi" olur |

### İş kuralları

- **BR-01** genişler: Hesap türü kayıtta seçilir. Ofis yöneticisi danışman, danışman da ofis yöneticisi olamaz.
- **BR-03** değişir: Danışman davetini yalnızca danışman hesabı, mal sahibi davetini yalnızca müşteri veya mal sahibi hesabı kabul eder.
- Ofisten çıkarılan danışmanın türü danışman kalır; yeni bir davetle dönebilir (K27).

### Yetkilendirme

- Kayıt kuralı yalnızca üç değerden birini kabul eder; `role` yine `customer` olmak zorundadır.
- Hiçbir güncelleme `accountType` alanını değiştiremez.
- Ofis kurma `office_owner`, danışman daveti kabulü `agent`, mal sahibi daveti kabulü `customer` türünü ister.
- Ek belge okuması yoktur, çünkü alan zaten okunan kullanıcı belgesindedir (AU-12).

### Hata yönetimi ve validasyon

- Tür seçilmeden kayıt gönderilmez: "Hesap türünü seçin."
- Uymayan davet: "Bu davet danışman hesabı içindir." veya "Bu davet müşteri hesabı içindir."

### Diğer modüllerle ilişkiler

Sonraki modüller yetkiyi `role` ve izinlerden okumaya devam eder; `accountType` yalnızca kayıt, ofis ve davet ekranlarında kullanılır.

### Kodlama standartları

`docs/03-technical-architecture.md` geçerlidir. Yeni paket eklenmez.

### Beklenen test senaryoları

| No | İzin verilen | Reddedilen |
|---|---|---|
| TS-38 | Üç türden biriyle kayıt | Türsüz, bilinmeyen türle veya `customer` dışında rolle kayıt |
| TS-39 | Yönetici hesabının ofis kurması | Danışman ve müşteri hesabının ofis kurması |
| TS-40 | Danışman hesabının danışman davetini kabulü | Yönetici ve müşteri hesabının kabulü |
| TS-41 | Müşteri hesabının mal sahibi davetini kabulü | Yönetici ve danışman hesabının kabulü |
| TS-42 | Alanı olmayan eski müşterinin mal sahibi olması | Türü sonradan değiştirme |
| TS-43 | Ekran: üç türün ana sayfası, kayıtta zorunlu seçim, giriş açıklaması | |

### Kabul kriterleri

- Ofis yöneticisi hesabı danışman olamıyor, danışman hesabı ofis kuramıyor; ikisi de güvenlik kurallarında engelleniyor.
- Hesap türleri kayıt ve giriş ekranlarında yazıyor.
- Önceden açılmış hesaplar çalışmaya devam ediyor.

### Kod adımları

1. Dokümanlar: `02`, `04`, `05`, `06` ve iki modül dokümanı
2. Model, güvenlik kuralları ve kural testleri
3. Kayıt ve giriş ekranları
4. Ana sayfalar, gelen davetler, "Ofis yöneticisi" yazısı, demo verisi
5. Kuralların gerçek projeye gönderilmesi (ayrıca onay istenir)

### Kararlar (2026-12-31 tarihinde onaylandı)

| No | Karar | Neden |
|---|---|---|
| K32 | Kayıtta üç hesap türü vardır: ofis yöneticisi, danışman, müşteri veya mal sahibi | Hoca birden fazla rol istiyor; ilanlara bakan müşteri de kaydolabilmeli |
| K33 | Tür seçmek yetki vermez. Danışman yine ofisten davet alır | Yoksa herkes kendini bir ofisin danışmanı yapabilirdi |
| K34 | Tür sonradan değişmez. Yanlış seçen kişi başka e-postayla kaydolur | "Sadece" isteğini kesin uygular; değiştirme ekranı ve kuralı gerekmez |
| K35 | Eski hesaplarda tür, bugünkü rolden anlaşılır | Var olan hesapları elle değiştirmek gerekmez |

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

**Öğrenci onayı (2026-12-31):** "Onaylıyorum, başla". K32 – K35 kararları kabul edildi.

**Adım 1: Dokümanlar (2026-12-31)**

- **Değişen:** `01` (K2), `02` (FR-AUTH-01, FR-OFF-01, BR-01, BR-03), `04` (`users`), `06` (rol geçişleri, AU-01) ve iki modül dokümanı.
- **Ad farkı:** Dokümanlarda rolün adı "ofis sahibi" olarak kalıyor, ekranlarda "Ofis yöneticisi" yazacak. `02` dokümanının başında belirtildi.

**Adım 2: Model ve güvenlik kuralları (2026-12-31)**

- **Üretilen:** `AccountType` modeli, `AppUser.accountType`, kayıt kuralında tür denetimi; ofis kurma ve iki davet kabulünde tür koşulu. Alanı hiçbir güncelleme kuralı değiştiremiyor.
- **Değişen testler:** Eski kural testlerinde aynı müşteri hem ofis kuruyor hem danışman oluyordu. Onaylanan karar bunu yasakladığı için testlere ayrı danışman ve yönetici hesapları eklendi; müşterinin reddedildiği de artık test ediliyor.
- **Kural okuma sayısı (AU-12):** Değişmedi.
- **Test:** `dart analyze` uyarısız, 270 uygulama testinin hepsi geçti. Kural testleri (TS-38 – TS-42) GitHub'da çalışacak.

**Adım 3: Kayıt ve giriş ekranları (2027-01-01)**

- **Üretilen:** Kayıtta ve kaydı tamamlamada zorunlu "Hesap türü" seçimi (`account_type_field.dart`), girişte hesap türlerinin açıklaması.
- **Test:** `dart analyze` uyarısız, 272 uygulama testinin hepsi geçti.
- **Denenmeyen:** Gerçek kayıt. Canlı kurallar `accountType` alanını henüz tanımadığı için yeni sürüm, kurallar gönderilmeden açılmamalı.

**Adım 4: Ana sayfalar ve davetler (2027-01-01)**

- **Üretilen:** Ofisi olmayan yönetici yalnızca "Ofis kur", ofisi olmayan danışman "Ofisinizden davet bekleniyor" kartını görüyor. Ofis kurma sayfası öteki türlere kapalı. Türe uymayan davet kabul edilemiyor, nedeni yazıyor. "Ofis sahibi" yazısı ekranlarda "Ofis yöneticisi" oldu.
- **Eklenen:** Ofisi olmayan yönetici ve danışmanın adının altında "Müşteri" yerine seçtiği tür yazıyor.
- **Değişen testler:** Onaylanan kararlarla değişen yazılar ve hesap türleri eski testlerde güncellendi.
- **Canlıda kalan fark:** `roles/office_owner` belgesindeki ad hâlâ "Ofis sahibi". Uygulama bu adı okumuyor; başlangıç verisi bir daha yüklenince düzelir.
- **Test:** `dart analyze` uyarısız, 278 uygulama testinin hepsi geçti.

**Adım 5: Kuralların gerçek projeye gönderilmesi (2027-01-01)**

- **Öğrenci isteği:** "Yeni güvenlik kurallarını gerçek portfoycep Firebase projesine gönder"
- **Yapılan:** `firestore.rules`, GitHub Actions testlerinden geçen `e6969c7` commit'indeki hâliyle gönderildi.
- **Denetim:** Oturum açmadan yapılan sekiz okuma ve bir yazma isteğinin hepsi reddedildi (403).
- **Kalan:** Danışman hesabıyla gerçek kayıt ve davet kabulü.
