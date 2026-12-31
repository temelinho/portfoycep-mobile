# P-015: Ofis, davetler ve roller modülü kodu

| | |
|---|---|
| **Tarih** | 2026-12-31 |
| **Aşama** | Kod |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Prompt onaylandı, kod sürüyor |
| **Çıktı** | `lib/` içinde aşağıdaki dosyalar, `firestore.rules`, `firestore.indexes.json`, `rules_test/`, `test/`, `tool/seed/` |

## Öğrenci isteği

> basla yap hepsini her işten sonra commit at

İstek [P-014](014-office-invitations-doc.md) ile ortaktır. Aşağıdaki detaylı promptu yapay zekâ, modül dokümanından yazdı. Dokümanın, promptun ve K26 – K31 kararlarının onayı:

> Onaylıyorum, başla

Önceki istekle birlikte bu onay altı adımın tamamını kapsar: her adım ayrı test edilir, ayrı commit ve push edilir. Gerçek Firebase projesini değiştiren işler yine ayrıca sorulur.

## Referans dokümanlar

- `docs/modules/02-office-invitations.md`: bu promptun ana kaynağı; akışlar, ekranlar, yetkiler, TS-18 – TS-38
- `docs/02-functional-requirements.md`: FR-OFF, BR-01 – BR-04, BR-18, 11. bölüm
- `docs/03-technical-architecture.md`: katmanlar, AR kuralları, hata mesajları
- `docs/04-database-design.md`: alanlar, 6, 7, 9 ve 12. bölüm
- `docs/05-ui-ux-guidelines.md`: rotalar, menü, boş durum metinleri, ölçüler
- `docs/06-authentication-authorization.md`: geçişler, izinler, AU kuralları

## Prompt

### Amaç ve kapsam

PortföyCep'in ofis, davet ve rol modülünü modül dokümanına göre kodla. Modül bitince bir müşteri ofis kurabilmeli, davet gönderebilmeli; davet edilen kişi kabul edince rolü, menüsü ve ana sayfası yeniden giriş yapmadan değişmelidir.

İlan, mal sahibi listesi ve bildirim **yazılmaz**.

Kod, `feature/auth` dalının ucundan açılan `feature/office` dalında yazılır. Her adım ayrı test edilir, prompt kaydına yazılır, ayrı commit ve push edilir:

| Adım | Yazılacaklar | Senaryolar |
|---|---|---|
| 1 | `tool/seed/` (betik, `roles.json`, `locations.json`), `models/permission.dart`, `models/city.dart`, `repositories/role_repository.dart`, `repositories/location_repository.dart`, `providers/permission_provider.dart`, `roles` ve `locations` kuralları | TS-18, TS-38 |
| 2 | `models/office.dart`, `repositories/office_repository.dart`, `providers/office_provider.dart`, `screens/office/office_form_screen.dart`, ofis kurma geçişi, ofis sahibi ana sayfası | TS-19, TS-20, TS-29 |
| 3 | `models/invitation.dart`, `models/owner.dart`, `repositories/invitation_repository.dart`, gönderilen davetler ekranı ve davet paneli | TS-21, TS-25, TS-30 |
| 4 | `models/agent.dart`, `repositories/agent_repository.dart`, gelen davetler ekranı, iki kabul geçişi, profilin kartla birlikte güncellenmesi, role göre ana sayfalar | TS-22 – TS-25, TS-28, TS-31 – TS-33 |
| 5 | Danışman listesi ve ayrıntısı, ofisten çıkarma, `screens/shell/app_shell.dart` (alt ve yan menü) | TS-26, TS-27, TS-34 |
| 6 | Uçtan uca deneme, kayıtların tamamlanması | Bütünü |

TS-35 – TS-37 ekran yazılan her adımda uygulanır.

### Veri modelleri ve koleksiyonlar

Alanlar `04` dokümanındaki gibidir. Modeller `fromMap` ile okunur; eksik veya yanlış tipte alan `AppException` verir (AR-37).

| Model | Not |
|---|---|
| `Permission` (enum) | `06`'nın 3. bölümündeki 21 izin; `id` değeri `office.create` biçimindedir |
| `City`, `District` | Uygulama açıkken bellekte tutulur; form her açıldığında 81 belge yeniden okunmaz (NFR-09) |
| `Office` | |
| `Invitation`, `InvitationStatus` | `ownerId` yalnızca mal sahibi davetinde dolu |
| `Agent`, `AgentStatus` | |
| `Owner` | Bu modülde yalnızca davetle oluşturulur ve bağlanır |

`Collections` sınıfına altı yeni ad eklenir. `firestore.indexes.json` dosyasına iki dizin eklenir: `agents` (`officeId`, `status`, `fullName`) ve `invitations` (`officeId`, `status`, `createdAt` ↓). Gelen davet sorgusu yalnızca eşitlik kullandığı için dizin istemez.

**Başlangıç verisi**

- `tool/seed/` ayrı bir Node.js klasörüdür ve tek bağımlılığı `firebase-admin` paketidir (K31). Betik aynı verilerle tekrar çalıştırılabilir, listede olmayan belgeyi silmez.
- Varsayılan hedef emülatördür. Gerçek proje ancak `--project portfoycep` açıkça yazılırsa ve `GOOGLE_APPLICATION_CREDENTIALS` tanımlıysa kullanılır. Anahtarın yolu veya içeriği ekrana yazılmaz.
- `.gitignore` dosyasına servis hesabı anahtarı kalıpları eklenir.
- İl ve ilçe listesi, lisansı açık bir kaynaktan alınır; kaynak ve tarih `tool/seed/README.md` dosyasına yazılır. 81 il, her ilde en az bir ilçe ve benzersiz kimlik testle denetlenir. İlçe sayısı resmî sayıyla karşılaştırılır.

### Ekranlar ve davranışlar

İçerik ve metinler modül dokümanının 4. ve 5. bölümündeki gibidir.

| Ekran | Dosya | Rota | Roller |
|---|---|---|---|
| SCR-24 | `screens/agent/agent_list_screen.dart` | `/agents` | OS |
| SCR-25 | `screens/agent/agent_detail_screen.dart` | `/agents/:id` | OS |
| SCR-26 | `screens/invitation/sent_invitations_screen.dart`, `invite_sheet.dart` | `/invitations` | OS |
| SCR-27 | `screens/invitation/my_invitations_screen.dart` | `/my-invitations` | MÜ, MS |
| SCR-28 | `screens/office/office_form_screen.dart` | `/office/new` MÜ, `/office` OS | |

- Ana sayfa role göre ayrı bileşenlere bölünür (`screens/home/`); ortak düzen `SignedInPage` olarak kalır.
- Listeler `ViewState` ve `StateView` ile gösterilir (AR-07, AR-08); 20'şer okunur ve aşağı çekilerek yenilenir (AR-16, AR-17).
- Alt menü `StatefulShellRoute` ile kurulur; sekme değişince sayfanın yeri korunur. Sekmeler role göre tek bir tabloda yazılır, sonraki modüller yalnızca satır ekler. Tek sekmeli rolde menü çizilmez.
- İptal, ret, kabul, çıkarma ve ofis kurma onay ister (NFR-08).
- Mal sahibi, danışman davetini görür ama "Kabul et" kapalıdır ve altında "Mal sahibi hesabıyla danışman olunamaz." yazar (BR-03).

### İş kuralları

**Transaction'lar.** Bütün yazmalar `runTransaction` ile ve 15 saniye sınırıyla yapılır; bağlantı yoksa kuyruğa girmez (AR-19, AR-20). Yeni kimlikler yazmadan önce üretilir (AR-21).

- **Kabul:** Davet transaction içinde yeniden okunur. Beklemede değilse hiçbir şey yazılmaz ve "Bu davet artık geçerli değil." hatası verilir. Danışmanda kart okunur: yoksa oluşturulur, `left` ise yeniden etkinleştirilir (K27).
- **Okunamayan belgeler:** Davet edilen kişi `owners` kaydını, ofis sahibi de danışmanın `users` belgesini okuyamaz. Bu iki belge transaction içinde okunmadan güncellenir; doğruluğunu kural denetler.
- **Ofis adı değişikliği:** Etkin kartlar ve bekleyen davetler önce sorguyla bulunur, sonra ofisle birlikte yazılır (K29).
- **Yinelenen davet:** Göndermeden önce aynı ofisten aynı adrese bekleyen davet aranır. Bu denetim uygulamadadır.
- **BR-18:** `core` veya ekran içine dağılmaz; tek bir `OpenDealsChecker` sınıfı ofis kurma ve davet kabulünden önce çağrılır. Bu modülde denetleyecek kayıt olmadığı için boş liste döner.

**İzinler.** `PermissionProvider`, oturumdaki rolün `roles` belgesini okur ve düğmelerin görünmesini belirler (K12). Belge okunamazsa izin gerektiren düğmeler gizlenir, ana sayfada hata ve "Tekrar dene" gösterilir. Rota koruması oturumdaki role bakar.

**Rol değişince yönlendirme.** Açık sayfa yeni role kapalıysa ana sayfaya uyarısız dönülür; "Bu sayfaya erişiminiz yok." yalnızca rol değişmemişse gösterilir. Karar yine ekran açmadan denenebilen işlevdedir.

### Yetkilendirme

Koşullar modül dokümanının 7. bölümündedir. Uygulama ayrıntıları:

- `06`'nın 6. bölümündeki `me()`, `can()` ve `ownOffice()` işlevleri dosyanın başına eklenir.
- Birlikte yazılan belgeler `getAfter()` ile karşılıklı doğrulanır: kullanıcı belgesi daveti ve kartı, davet kullanıcı belgesini, kart kullanıcı belgesini denetler. Biri eksikse işlemin tamamı reddedilir.
- Her güncellemede değişen alanlar `affectedKeys().hasOnly()` ile sınırlanır (AU-07); zamanlar `request.time` olur (AU-10).
- `get` ve `list` ayrı yazılır (AU-11). Gelen davet listesi, sorguda oturumdaki e-posta süzgeci olmadan reddedilir.
- E-posta karşılaştırması `request.auth.token.email.lower()` iledir ve `email_verified` istenir (BR-03).
- `users` güncelleme kuralı beş ayrı koşulun "veya" birleşimidir: profil, ofis kurma, danışman kabulü, mal sahibi kabulü, çıkarma. Her biri kendi değişebilecek alanlarını ayrıca sınırlar; iki geçiş tek istekte birleştirilemez.
- Belge okuma çağrısı her geçiş için sayılır ve kural dosyasında değil bu kayıtta yazılır: işlem başına en fazla 10, transaction başına en fazla 20 (AU-12).
- Kurallar yayındaki 4A davranışını değiştirmez; `users.test.js` testleri olduğu gibi geçmeye devam eder.

Kuralların, dizinlerin ve başlangıç verisinin gerçek projeye gönderilmesi 2. adımdan önce öğrenciye ayrıca sorulur. Sıra önemlidir: `roles` verisi olmadan ofis kurulamaz.

### Hata yönetimi ve validasyon

- Sınırlar `core/constants/limits.dart`, denetimler `core/utils/validators.dart` içine eklenir: ofis adı 3–60, adres 10–200 karakter, ofis telefonu 0 ile başlayan 11 hane, e-posta biçimi. Aynı sınırlar kurallarda da vardır (AU-09).
- Kaydedilen metinlerin başındaki ve sonundaki boşluk atılır, e-posta küçük harfe çevrilir.
- İl değişince seçili ilçe temizlenir. İl listesi okunamazsa form yerine hata ve "Tekrar dene" gösterilir.
- Sunucu hatası formu silmez. İnternet yokken gönderme düğmeleri kapalıdır (NFR-05).
- Kabul veya çıkarma sırasında `permission-denied` dönerse kayıt bu arada değişmiş olabilir; liste yenilenir ve mesaj gösterilir.
- Günlüğe e-posta, ad, telefon veya kimlik yazılmaz (AR-15).

### Diğer modüllerle ilişkiler

- `UserRepository.updateProfile` danışmanda kartı da aynı transaction'da yazar; profil ekranı değişmez.
- Portföy modülü `PermissionProvider`, `LocationRepository`, `agents` sayacı ve `owners` kaydını kullanır.
- Bildirimler modülü davet yanıtına bildirim ekler; bu modülde ofis sahibi sonucu gönderilen davetler listesinde görür.
- `default_closed.test.js` listesinden bu modülde açılan koleksiyonlar çıkarılır, diğerleri kapalı kalır.

### Kodlama standartları

- AR-01 – AR-22 ve AR-35 – AR-40 geçerlidir. Uygulamaya yeni paket eklenmez; `firebase-admin` yalnızca `tool/seed/` içindedir.
- Yeni davranış önce var olan bileşenlerle kurulur: `FormPage`, `BusyButton`, `PhoneField`, `EmailField`, `StatusChip`, `ConfirmDialog`, `StateView`, `UserAvatar`.
- Kural testleri konu başına ayrı dosyadadır; ortak hazırlık `rules_test/support.js` dosyasına taşınır.
- Her adımın sonunda `dart format`, `flutter analyze`, `flutter test` ve kural testleri hatasız olmalıdır. Kural testleri GitHub Actions'ta çalışır; bilgisayarda emülatör açmadan önce öğrenciye sorulur.

### Beklenen test senaryoları

Senaryoların tam metni modül dokümanının 9. bölümündedir. Test adı senaryo numarasını içerir.

| Senaryo | Nasıl denenir |
|---|---|
| TS-18 – TS-28 | `rules_test/`, emülatörde. İzinler `tool/seed/roles.json` dosyasından okunur. Her reddedilen isteğin geçen eşi vardır (AU-13) ve tek farkı reddedilme nedenidir. |
| TS-29, TS-32 | Oturum, yönlendirme ve ekran testi birlikte |
| TS-30, TS-33 | Repository testi `fake_cloud_firestore` ile; mesajlar ekran testiyle |
| TS-31, TS-34, TS-36 | Ekran testleri |
| TS-35 | Yönlendirme işlevi, beş rota ve dört rolün bütün eşleşmeleriyle |
| TS-37 | Her yeni ekran 360 dp genişlik ve 1,3 kat yazıyla |
| TS-38 | Veri dosyalarını okuyan birim testi; `Permission` değerleri `roles.json` ile karşılaştırılır |

### Kabul kriterleri

- TS-18 – TS-38 geçer, GitHub Actions'ın iki işi de yeşildir.
- Gerçek projede üç hesapla ofis kurma, iki tür davet ve çıkarma Chrome'da görülmüştür.
- Rolünü davetsiz değiştirmeyi deneyen her istek backend tarafından reddedilir.
- Modül Android'de de denenmiştir.
- Dokümanlar kodun son hâliyle aynıdır.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|
| 1 | "actım ve hesap kurdum kendi mailimle sen şimdi suni veri koy biraz bu sekılde cok bos" | Yeni kurulan ofiste ekranlar boş görünüyordu. Veriler ekrana gömülmedi, gerçek veritabanına yazıldı. | `tool/seed/demo.js`, `connect.js`, `seed.js`, `README.md` |
| 2 | "danısanın maili de olsun ofiste" (isteğin tamamı [P-016](016-account-types.md) içinde) | Ofis, danışmanın e-postasını göremiyordu. Danışman kartını oturum açan herkes okuyabildiği için adres karta yazılmadı; danışmanın kabul ettiği davetten okunuyor. Güvenlik kuralı değişmedi. 268 uygulama testinin hepsi geçti. | `agent_detail_screen.dart`, `agent_detail_provider.dart`, `invitation_repository.dart` ve testleri |

## Sonuç ve inceleme

**Kural testlerinin yeri:** Yapay zekânın "Kural testleri için bilgisayarında Firestore test sunucusunu arka planda açıp kapatabilir miyim?" sorusuna öğrenci "Hayır, yalnızca GitHub'da" cevabını verdi. Kural testleri bu yüzden her push'tan sonra GitHub Actions'ta çalışır; hata çıkarsa ayrı bir düzeltme commit'i yapılır.

**Adım 1: Başlangıç verisi ve izinler (2026-12-31)**

- **Üretilen:** `tool/seed/` (betik, 4 rol, 81 il ve 973 ilçe); `Permission` ve `City` modelleri; `RoleRepository`, `LocationRepository`, `PermissionProvider`; `roles` ve `locations` kuralları ve testleri.
- **Eklenen:** GitHub Actions kural testinden önce kurulum betiğini de emülatörde çalıştırıyor. Kalan kural testleri çalıştırmanın özet sayfasında görünüyor (`rules_test/github_reporter.js`).
- **Prompttan ayrılan:** `users.test.js` ve `default_closed.test.js` ortak hazırlık dosyasına taşınmadı; çalışan testlere dokunulmadı, `support.js` dosyasını yeni testler kullanıyor.
- **İncelemede bulunan:** Vikipedi listesindeki "Karadeniz Ereğli" resmî adıyla "Ereğli" yapıldı. Bilgisayardaki ilk test çalıştırması bir tip hatası yüzünden takıldı, hata düzeltildi.
- **Test:** `dart analyze` uyarısız, 172 uygulama testinin hepsi geçti. Betiğin gerçek proje korumaları (anahtar yoksa ve emülatör açıkken durması) denendi.
- **Denenmeyen:** Betiğin gerçek projede çalışması.

**Adım 2: Ofis kurma ve düzenleme (2026-12-31)**

- **Üretilen:** `Office` modeli, `OfficeRepository`, `OfficeProvider`, `LocationProvider`, `OpenDealsChecker`; ofis formu (`/office/new`, `/office`); ana sayfada ofis kartı ve "Ofis kur"; `offices` kuralı ve `users` içindeki ofis kurma geçişi.
- **Eklenen:** Rol değiştiği için kapanan sayfadan ana sayfaya uyarısız dönülür. Ofis kurma yinelenirse ikinci ofis oluşmaz; kimlik form açılınca üretilir ve kullanıcı belgesi önce okunur.
- **Prompttan ayrılan:** Ofis adı değişince davet ve kartların güncellenmesi (K29) bu koleksiyonların açıldığı 3. ve 4. adıma kaldı. Kuralların ve başlangıç verisinin gerçek projeye gönderilmesi bu adımdan önce değil, modülün kodu bitince sorulacak; o zamana kadar uygulama gerçek hesapla denenmez.
- **Kural okuma sayısı (AU-12):** Ofis kurma 5 çağrı (`users`, `roles`, işlem sonrası `users`, ofisin varlığı, işlem sonrası ofis), ofis güncelleme 2.
- **Test:** `dart analyze` uyarısız, 196 uygulama testinin hepsi geçti. Kural testleri yazıldı (TS-19, TS-20); GitHub'daki çalıştırma, Actions gecikmesi yüzünden bu kayıt yazılırken kuyruktaydı.
- **Denenmeyen:** Gerçek hesapla ofis kurma.

**Adım 3: Davet gönderme (2026-12-31)**

- **Üretilen:** `Invitation` ve `Owner` modelleri, `InvitationRepository`, gönderilen davetler ekranı ve davet paneli, ofis sahibi ana sayfasında bekleyen davet sayısı, `invitations` ve `owners` kuralları, `invitations` dizini. Ofis adı değişince bekleyen davetler de güncelleniyor (K29).
- **Ortak parçalar:** Sayfalı liste (`PagedList`, `PagedListView`, `ListPage`) ve tek işlem kuralı (`SingleOperation`) sonraki modüllerde de kullanılacak biçimde yazıldı.
- **Eklenen:** Listelerde "Yenile" düğmesi var, çünkü Chrome'da fareyle aşağı çekilemiyor. Hesabına bağlanmış mal sahibi yeniden davet edilirse neden yazıyor.
- **İncelemede bulunan:** Sayfa sorgusunda sıra AR-16'ya ters yazılmıştı, test yakaladı ve düzeltildi.
- **Kural okuma sayısı (AU-12):** Mal sahibi daveti 4 çağrı, iptal 2, ofis adı değişikliği 3 (aynı belgeler önbellekten sayılır).
- **Test:** `dart analyze` uyarısız, 221 uygulama testinin hepsi geçti. Kural testleri yazıldı (TS-20, TS-21, TS-25), GitHub kuyruğunda.
- **Denenmeyen:** Gerçek hesapla davet gönderme.

**Adım 4: Gelen davetler ve roller (2026-12-31)**

- **Üretilen:** `Agent` modeli, gelen davetler ekranı, ana sayfada davet bandı, danışman ve mal sahibi davetinin kabulü, ret, danışman kartı, profilin kartla birlikte güncellenmesi; `users` içindeki iki kabul geçişi, `agents` kuralları ve `owners` hesap bağlama kuralı. Ofis adı değişince danışman kartları da güncelleniyor (K29).
- **Eklenen:** `agents` belgesine `joinedAt` alanı eklendi (`04` güncellendi): danışman ayrıntısı katılma tarihini gösteriyor, yeniden etkinleşen kartta ise `createdAt` ilk katılmayı gösterirdi. "Gelen davetler" ve "Ofis bilgileri" `05`'teki ekran akışına uygun olarak profilden de açılıyor.
- **Prompttan ayrılan:** `agent_repository.dart` ve ana sayfadaki danışman sayısı, ilk kullanıldıkları 5. adıma kaldı. Ana sayfa bölümleri ayrı bileşenlerde, hangi rolde hangisinin göründüğü `home_screen.dart` içinde tek bir `switch` ifadesinde.
- **İncelemede bulunan:** Eski bir ana sayfa testinde ofisi olmayan danışman vardı; kuralların izin vermediği bu test verisine ofis eklendi, beklenen sonuç değişmedi.
- **Kural okuma sayısı (AU-12):** Danışman kabulü 6, mal sahibi kabulü 6 çağrı.
- **Test:** `dart analyze` uyarısız, 241 uygulama testinin hepsi geçti. Kural testleri yazıldı (TS-20, TS-22 – TS-25, TS-27, TS-28), GitHub kuyruğunda.
- **Denenmeyen:** Gerçek hesapla davet kabulü; bunun için doğrulanmış e-posta gerekiyor.

**Adım 5: Danışmanlar ve alt menü (2026-12-31)**

- **Üretilen:** `AgentRepository`, danışman listesi ve ayrıntısı, ofisten çıkarma, alt ve yan menü (`app_shell.dart`), ana sayfada danışman sayısı, `users` ve `agents` içindeki çıkarma kuralları, `agents` dizini.
- **Eklenen:** Çıkarma sırasında kart bu arada değişmişse ayrıntı yeniden okunuyor. Ana sayfa sekmesine her dönüşte sayılar yenileniyor. Geri tuşu önce ana sayfaya, oradan uygulama dışına çıkıyor (`05`, 3. bölüm).
- **Bilinen sınır:** Danışman listesini Firestore sıralıyor; Ç, İ, Ş gibi harfle başlayan adlar Türkçe sıraya göre değil, listenin sonunda geliyor.
- **Kural okuma sayısı (AU-12):** Çıkarma 5 çağrı.
- **Test:** `dart analyze` uyarısız, 267 uygulama testinin hepsi geçti. Kural testleri yazıldı (TS-26), GitHub kuyruğunda.
- **Denenmeyen:** Gerçek hesapla çıkarma, Android.

**Adım 6: Uçtan uca deneme ve kayıtlar (sürüyor)**

- **Görsel denetim (2026-12-31):** Sekiz yeni ekran 360 × 640 boyutunda ve 1,3 kat yazıyla, örnek veriyle çizdirilip incelendi. Danışman ayrıntısındaki gereksiz "Değiştirilemez" yazıları kaldırıldı, "Davet et" düğmesi ana renge çevrildi. Düzeltmeden sonra 267 uygulama testinin hepsi yeniden geçti.
- **Kural testleri (2026-12-31):** GitHub Actions'taki arıza geçince 22–30. çalıştırmaların hepsi başarılı oldu. 4B kural testleri böylece ilk kez çalıştı ve düzeltme gerektirmedi.
- **Öğrenci isteği:** "Hadi be. Devam et, kalan işleri yap. Commit at her seferinde." (kuralların ve dizinlerin gerçek projeye gönderilmesi sorusuna cevap)
- **Gerçek projeye gönderme (2026-12-31):** `firestore.rules` ve `firestore.indexes.json`, testlerden geçen `ecbdcdf` commit'indeki hâliyle `portfoycep` projesine gönderildi.
- **Denetim:** Oturum açmadan yapılan dokuz okuma ve bir yazma isteğinin hepsi gerçek projede reddedildi (403).
- **Tarayıcı denetimi (2026-12-31):** Web derlemesi açıldı: giriş ekranı doğru göründü, oturumsuz `/agents` adresi girişe yönlendi, konsolda hata yok. Giriş gerektiren ekranlar gerçek hesapla henüz açılmadı.
- **Başlangıç verisi (2026-12-31):** Öğrenci hizmet hesabı anahtarını oluşturdu ("indirdim indirilenler kalsorunde bak bi"). `tool/seed/seed.js`, boş olan `roles` ve `locations` koleksiyonlarına 4 rol ve 81 il belgesi yazdı. Belgeler geri okunup dosyalarla karşılaştırıldı, 85'i de aynı. Anahtar repo dışında; işi bitti, öğrenci silecek.
- **Gerçek hesapla deneme (2026-12-31):** Öğrenci Chrome'da kaydoldu ve ofisini kurdu. Gerçek projede ofis belgesinin oluştuğu ve rolün `office_owner` olduğu görüldü.
- **Demo verisi (2026-12-31):** `demo.js` öğrencinin ofisine 38 belge yazdı: 7 danışman, 5 mal sahibi kaydı, 17 davet ve 9 kullanıcı belgesi. Uygulamanın danışman ve davet sorguları gerçek projede çalıştırıldı, yeni dizinler cevap verdi. Danışman, kullanıcı ve davet ilişkilerinde tutarsızlık yok.
- **Kalan:** Doğrulama e-postası, üç hesapla Chrome denemesi, Android denemesi.
