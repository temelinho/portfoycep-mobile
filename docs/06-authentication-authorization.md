# 06 – Kimlik Doğrulama ve Yetkilendirme

| | |
|---|---|
| **Durum** | Onaylandı |
| **Prompt** | [P-009](prompts/009-authentication-authorization.md) |
| **Dayandığı dokümanlar** | [02 – Fonksiyonel Gereksinimler](02-functional-requirements.md), [03 – Teknik Mimari](03-technical-architecture.md), [04 – Veritabanı Tasarımı](04-database-design.md), [05 – UI/UX](05-ui-ux-guidelines.md) |

Kimlik doğrulamayı Firebase Authentication, yetkilendirmeyi Firestore Security Rules yapar. Uygulamanın ekran ve düğme gizlemesi yalnızca kullanım kolaylığıdır, güvenlik önlemi sayılmaz (NFR-01). `firestore.rules` ve kural testleri bu dokümandan üretilir.

**Roller:** OS = ofis sahibi, ED = emlakçı, MS = mal sahibi, MÜ = müşteri

## 1. Kimlik doğrulama

Tek giriş yöntemi e-posta ve paroladır.

| İşlem | Davranış |
|---|---|
| Kayıt | Authentication hesabı açılır, ardından `users/{uid}` belgesi `customer` rolüyle yazılır ve doğrulama e-postası gönderilir. Belge yazılamazsa sonraki girişte eksik belge tamamlatılır. |
| Giriş | Başarısız girişte e-postanın mı parolanın mı yanlış olduğu söylenmez. |
| Oturum | Firebase oturumu cihazda saklar ve yeniler (FR-AUTH-04). Parola uygulamada tutulmaz. |
| Parola sıfırlama | Adres kayıtlı olsun olmasın aynı mesaj gösterilir: "Bu adrese kayıtlı bir hesap varsa bağlantı gönderdik." |
| E-posta doğrulama | Uygulama doğrulama olmadan da kullanılır; davetleri görmek ve kabul etmek için zorunludur (BR-03). Doğrulamadan sonra oturum bilgisi yenilenir, yoksa kurallar eski değeri görür. |
| Çıkış | Gerçek zamanlı dinleyiciler kapatılır, oturum sonlandırılır ve cihazdaki Firestore önbelleği silinir. Aynı telefonu kullanan bir sonraki kişi eski verileri göremez. |

Önbelleği silmek için Firestore bağlantısının kapatılıp yeniden açılması gerekir. Bunun aynı uygulama oturumunda sorunsuz çalıştığı 4. aşamada cihazda denenecektir.

## 2. Rol geçişleri

```mermaid
stateDiagram-v2
    [*] --> Müşteri: kayıt
    Müşteri --> OfisSahibi: yönetici hesabı ofis kurar
    Müşteri --> Emlakçı: emlakçı hesabı daveti kabul eder
    Müşteri --> MalSahibi: müşteri hesabı mal sahibi davetini kabul eder
    MalSahibi --> MalSahibi: başka ofisin davetini kabul eder
    Emlakçı --> Müşteri: ofisten çıkarılır
```

Diyagramdaki "Müşteri" roldür. Hangi oka gidilebileceğini kayıtta seçilen `accountType` belirler (K32).

Kullanıcı rol alanını tek başına değiştiremez. Her geçiş başka bir belgeyle aynı toplu yazmada yapılır ve kural ikisini birlikte doğrular.

| Geçiş | Backend'in doğruladığı |
|---|---|
| Kayıt | Belge kimliği `uid`, rol `customer`, hesap türü üç değerden biri, ofis boş, `ownerIds` boş, e-posta oturumdakiyle aynı |
| Ofis kurma | Rol müşteri, hesap türü ofis yöneticisi; ofis daha önce yok ve aynı işlemde bu kullanıcının sahipliğiyle oluşuyor |
| Emlakçı daveti | Hesap türü emlakçı; davet bekliyor; e-posta oturumdakiyle aynı ve doğrulanmış; rol ve ofis davettekiyle aynı; davet aynı işlemde kabul ediliyor; emlakçı kartı oluşuyor veya `left` durumundan yeniden etkinleşiyor |
| Mal sahibi daveti | Yukarıdaki davet koşulları; `ownerIds` listesine yalnızca davetteki kayıt ekleniyor; hesap türü müşteri, rol müşteri veya mal sahibi |
| Emlakçı çıkarma | İşlemi yapan aynı ofisin sahibi; `openPropertyCount` sıfır; kart `left` oluyor; rol `customer`, ofis boş |

- **AU-01** Rol, ofis ve `ownerIds` alanları yalnızca bu geçişlerle değişir. Profil güncellemesi yalnızca ad, telefon ve profil resmini değiştirebilir. `accountType` kayıttan sonra hiç değişmez.
- **AU-02** Yetki her istekte `users` belgesinden okunduğu için çıkarılan emlakçının erişimi yeniden giriş beklenmeden kesilir.
- **AU-03** Ofis sahibinin rolü uygulamadan bırakılamaz ve devredilemez. Bu işlem kapsam dışıdır.

## 3. İzinler

`roles/{rol}` belgesinin `permissions` listesi. Uygulama menüleri ve Security Rules aynı listeyi okur (K12).

| İzin | OS | ED | MS | MÜ |
|---|---|---|---|---|
| `office.create` | | | | ✓ |
| `office.update` | ✓ | | | |
| `invitation.manage` | ✓ | | | |
| `agent.remove` | ✓ | | | |
| `property.create` | | ✓ | | |
| `property.update` | ✓ | ✓ | | |
| `property.delete` | ✓ | ✓ | | |
| `property.transfer` | ✓ | | | |
| `owner.manage` | ✓ | ✓ | | |
| `customer.read` | ✓ | ✓ | | |
| `customer.manage` | | ✓ | | |
| `favorite.manage` | | | | ✓ |
| `appointment.create` | | ✓ | | ✓ |
| `appointment.decide` | | ✓ | | |
| `appointment.cancel` | | ✓ | | ✓ |
| `offer.create` | | | | ✓ |
| `offer.decide` | | ✓ | | |
| `request.manage` | | | | ✓ |
| `request.match` | | ✓ | | |
| `report.view` | ✓ | ✓ | | |
| `log.view` | ✓ | | | |

Mal sahibinin izin listesi boştur: yalnızca kendi kayıtlarını okur, bu da izinle değil sahiplikle verilir. Yayındaki ilanları okumak, kendi profilini ve bildirimlerini yönetmek bütün kullanıcılara açıktır.

- **AU-04** Yazma işleminde **izin** (rol bunu yapabilir mi) ve **sahiplik** (bu kayıt üzerinde yapabilir mi) birlikte aranır. Biri eksikse istek reddedilir.
- **AU-14** `favorite.manage`, `offer.create`, `request.manage` ve müşterinin `appointment.create` iznini kullanarak kayıt oluşturması için hesap türü de "müşteri" olmalıdır (BR-20). Önceden açılmış kaydı iptal etmek veya geri çekmek için tür aranmaz.
- **AU-05** `roles` belgeleri yalnızca kurulum betiğiyle değişir, istemciden yazılamaz.

## 4. Sahiplik

| Terim | Koşul |
|---|---|
| Kendi (emlakçı) | `agentId` kullanıcının kimliği **ve** `officeId` kullanıcının şu anki ofisi |
| Ofis | Kullanıcı ofis sahibi **ve** `officeId` kullanıcının ofisi |
| Kendi (müşteri) | `customerId` veya `userId` kullanıcının kimliği |
| Bağlı mülk (mal sahibi) | `ownerId`, kullanıcının `ownerIds` listesinde |

Emlakçıda ofis koşulu bilerek vardır. Yalnızca `agentId` kontrol edilseydi, ofisten çıkarılan emlakçı satılmış ilanlarının açık adresini ve mal sahibi bilgisini okumaya devam ederdi.

## 5. Yetki matrisi

O = oluşturma, R = okuma, G = güncelleme, S = silme. Boş hücre erişim yok demektir. Bütün satırlar için oturum gerekir; oturumsuz hiçbir belge okunamaz.

### Ana koleksiyonlar

| Koleksiyon | OS | ED | MS | MÜ |
|---|---|---|---|---|
| `users` | R G kendi | R G kendi | R G kendi | O R G kendi |
| `roles` | R | R | R | R |
| `offices` | R G kendi ofisi | R kendi ofisi | | O (ofis kurma) |
| `invitations` | O R G ofis (iptal) | | R G kendine gelen | R G kendine gelen |
| `agents` | R herkes; G ofis (çıkarma, sayaç) | O R G kendi; R herkes | R herkes | R herkes; O G (davet kabulü, K27) |
| `owners` | O R G ofis | O R G kendi eklediği | R G kendi (hesap bağlama) | G (hesap bağlama) |
| `customers` | R ofis | O R G kendi | | |
| `properties` | R yayında ve ofis; G ofis; S ofis taslağı | O; R yayında ve kendi; G kendi; S kendi taslağı | R yayında ve bağlı mülk | R yayında |
| `property_features` | R | R | R | R |
| `locations` | R | R | R | R |
| `appointments` | R ofis; G (ilan kapatma, devir) | O R G kendi | R bağlı mülk | O R kendi; G kendi (iptal) |
| `appointment_slots` | R; O S (ilan kapatma, devir) | R; O S kendi | R | R; S kendi randevusunun |
| `offers` | R ofis; G (ilan kapatma, devir) | R G kendi | R bağlı mülk | O R G kendi |
| `customer_requests` | R etkin olanlar (K66) | R etkin olanlar | | O R G kendi |
| `favorites` | | | | O R S kendi |
| `notifications` | R G S kendi; O | R G S kendi; O | R G S kendi; O | R G S kendi; O |
| `activity_logs` | O R ofis | O | | |

### Alt koleksiyonlar

| Koleksiyon | OS | ED | MS | MÜ |
|---|---|---|---|---|
| `property_images` | O R G S ofis | O R G S kendi; R yayında | R yayında ve bağlı mülk | R yayında |
| `property_private` | O R G S ofis | O R G S kendi | | |
| `appointment_private/contact` | R ofis | O R kendi | | O R kendi |
| `appointment_private/result` | R ofis | O R G kendi | | |
| `offer_private` | R ofis | R kendi | | O R kendi |
| `offer_events` | R ofis | O R kendi | R bağlı mülk | O R kendi |
| `customer_notes` | R ofis | O R S kendi | | |

Güncelleme yetkisi bütün alanları kapsamaz: kural, değişen alanları ve durum geçişini `02` dokümanının 9. bölümüne göre sınırlar. Ekranların izinli rolleri `05` dokümanının 2. bölümündedir.

## 6. Security Rules yapısı

Ortak işlevler dosyanın başında bir kez tanımlanır:

```
function me()  { return get(/databases/$(db)/documents/users/$(request.auth.uid)).data; }
function can(p) {
  return request.auth != null
    && p in get(/databases/$(db)/documents/roles/$(me().role)).data.permissions;
}
function ownAgent(d)  { return d.agentId == request.auth.uid && d.officeId == me().officeId; }
function ownOffice(d) { return me().role == 'office_owner' && d.officeId == me().officeId; }
```

- **AU-06** Varsayılan kapalıdır. Kuralı yazılmamış koleksiyona erişilemez, `match /{document=**}` ile genel izin verilmez.
- **AU-07** Güncellemede değişebilecek alanlar `diff().affectedKeys().hasOnly([...])` ile sınırlanır.
- **AU-08** İstemcinin gönderdiği `officeId`, `agentId` ve `ownerId` değerleri ilan belgesindekiyle karşılaştırılır.
- **AU-09** Alan tipleri ve `02` dokümanının 11. bölümündeki sınırlar oluşturma ve güncellemede denetlenir.
- **AU-10** Zaman kontrolü `request.time` ile yapılır; `createdAt` ve `updatedAt` alanları `request.time` değerine eşit olmalıdır.
- **AU-11** Tek belge okuma (`get`) ile liste okuma (`list`) gerektiğinde ayrı yazılır. Sorgular, kuralın istediği filtreyi içermelidir; kural sonuçları süzmez, uygun olmayan sorguyu tümden reddeder.
- **AU-12** Bir işlemin kuralı en fazla 10, toplu yazmanın tamamı en fazla 20 belge okuma çağrısı yapabilir. Yeni kural yazılırken sayılır.

### Bildirim oluşturma

Bildirimi, işlemi yapan kullanıcının uygulaması yazar. Kural şunları ister: `actorId` oturumdaki kullanıcıdır, kaynak kayıt gerçekten vardır, hem yazan hem alıcı o kaydın tarafıdır. Alıcı yalnızca `isRead` alanını değiştirebilir. Bildirim serbest metin taşımaz; uygulama metni `type` ve `params` alanlarından üretir.

## 7. Kötüye kullanım senaryoları

| Senaryo | Önlem |
|---|---|
| Müşteri kendini emlakçı veya ofis sahibi yapar | Rol geçişleri başka belgeyle doğrulanır (2. bölüm) |
| Başkasının e-postasıyla kaydolup davetini kabul eder | Doğrulanmamış e-posta daveti göremez |
| Emlakçı başka ofisin müşteri ve tekliflerini okur | Ofis koşulu |
| Ayrılan emlakçı eski bilgilere erişir | AU-02 ve sahiplikte ofis koşulu |
| Müşteri rakip teklifleri görür | Teklif yalnızca taraflarına açık; ilanda teklif sayısı gösterilmez |
| Mal sahibi veya emlakçı müşterinin telefonunu izinsiz öğrenir | İletişim ayrı belgede; talepler kimliksiz (K8) |
| İstemci, tutarı veya durumu sırası gelmeden değiştirir | Durum geçişi kontrolü (BR-11) |
| İşlem kaydı silinerek iz gizlenir | `activity_logs` güncelleme ve silmeye kapalı |
| Sahte bildirimle kullanıcı yanıltılır | Taraf kontrolü, serbest metin yok |
| Ele geçirilen telefon veya APK içindeki API anahtarı | Anahtar yetki vermez, bütün erişim oturum ve kurala bağlıdır (AR-29) |

## 8. Backend'in tam uygulayamadığı kontroller

Veriye erişen sunucu kodu olmadığı için (K4) aşağıdakiler uygulamaya bağlıdır. Hiçbiri başkasının verisine erişim sağlamaz.

| Kontrol | Değiştirilmiş bir uygulama ne yapabilir | Etkisi |
|---|---|---|
| BR-18 açık işlem kontrolü | Açık teklifi olan müşteri daveti kabul eder | Eski teklifi açık kalır, emlakçı reddedebilir |
| BR-12, BR-13, BR-15 diğer kayıtlar | Emlakçı kapanan ilanın diğer tekliflerini açık bırakır | İkinci satış yine olamaz |
| `imageCount` | Emlakçı fotoğrafsız ilanı yayına alır | Yalnızca kendi ilanı eksik görünür |
| `openPropertyCount` | Emlakçı kendi sayacını yanlış yazar | Çıkarma engellenebilir veya ilanlar devredilmeden çıkarılabilir; ilanlar ofis sahibinde kalır |
| Aynı adrese ikinci bekleyen davet | Ofis sahibi aynı kişiye iki davet gönderir | Biri kabul edilince diğeri rol koşulunu sağlamaz veya ikinci mal sahibi kaydını bağlar |
| Ofis adının kart ve davetlere yazılması | Ofis sahibi yalnızca ofis belgesini değiştirir | Kendi kartlarında eski ad görünür |
| Bildirim yazılması | Emlakçı bildirim göndermez | Kayıt ilgili ekranda yine görünür |

### E-posta sunucusu (K36)

`tool/mailer` isteği yapanın oturum anahtarıyla Firestore'dan daveti ve kullanıcıyı okur. Servis hesabı anahtarı kullanmaz, güvenlik kurallarını atlamaz.

| Kötüye kullanım | Engel |
|---|---|
| Sunucuyu başkasına e-posta atmak için kullanmak | Alıcı ve metin istekten alınmaz, davetten okunur |
| Başka ofisin daveti için gönderim | Kullanıcı davetin ofisinin yöneticisi olmalıdır |
| Aynı kişiye art arda gönderim | Bekleyen her davet için bir kez gönderilir |
| Başka bir siteden istek | Yalnızca uygulamanın adresine izin verilir; sunucu yalnızca bu bilgisayardan erişilir |
| Gmail parolasının sızması | Google hesabının asıl parolası değil, iptal edilebilen uygulama parolası kullanılır; `.env` repoya girmez (AR-28) |

## 9. Test planı

Kural testleri `rules_test/` klasöründe, Firestore emülatöründe çalışır (AR-32). Her modülün kuralı kendi testleriyle birlikte yazılır.

- **AU-13** Her izinli işlem için en az bir geçen, her rol ve sahiplik sınırı için en az bir reddedilen test yazılır. Reddedilen test, aynı isteğin yetkili kullanıcıyla geçtiği bir testle eşlenir; böylece istek yanlış bir nedenle reddediliyorsa fark edilir.

| Modül | Mutlaka bulunacak reddetme testleri |
|---|---|
| Giriş ve roller | Rol yükseltme, davetsiz ve başkasının davetiyle katılma, doğrulanmamış e-posta, davetin ikinci kez kullanılması, başka ofisin emlakçısını çıkarma |
| Portföy | Başkasının ilanını güncelleme (AC-05), yayınlanmış ilanı silme, müşterinin gizli belgeyi okuması, eksik ilanı yayına alma |
| Favoriler | Başkasının favorilerini okuma |
| Randevular | Kilitsiz veya çakışan onay (AC-06), geçersiz saat, mal sahibinin iletişim bilgisini okuması |
| Teklifler | Başkasının teklifini okuma (AC-08), mal sahibinin kabulü (AC-09), sıra dışı tutar değişikliği, kapalı ilana teklif |
| Talepler ve bildirimler | Altıncı talep, emlakçının duraklatılmış talebi okuması, ilgisiz kişiye bildirim |
| Raporlar | Başka ofisin kayıtlarını sorgulama (AC-11), işlem kaydını değiştirme |

## 10. Bu dokümanda alınan yeni kararlar

Hepsi 2026-12-22 tarihinde kabul edildi.

| No | Karar | Gerekçe |
|---|---|---|
| K19 | Davetler e-posta doğrulanmadan görünmez | Başkasının adresiyle kaydolan kişi, onu hangi ofisin davet ettiğini öğrenemez |
| K20 | Çıkışta cihazdaki veri önbelleği silinir | Ortak kullanılan telefonda müşteri bilgisi kalmaz |
| K21 | Ofis sahipliği devredilemez ve bırakılamaz | Kapsamı küçük tutar; ders gereksinimlerinde yoktur |
