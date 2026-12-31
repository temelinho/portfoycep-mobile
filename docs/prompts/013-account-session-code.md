# P-013: Hesap ve oturum modülü kodu

| | |
|---|---|
| **Tarih** | 2026-12-27 |
| **Aşama** | Kod |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Prompt onaylandı, kod sürüyor |
| **Çıktı** | `lib/` içinde aşağıdaki dosyalar, `firestore.rules`, `rules_test/users.test.js`, `test/` |

## Öğrenci isteği

> Pushla ve başla

Yapay zekânın "Bu commit'i `feature/setup` dalına pushlayıp P-013 promptunu yazmaya başlayayım mı?" sorusuna cevaptır. Aşağıdaki detaylı promptu yapay zekâ, onaylı modül dokümanından yazdı.

Promptun onayı ve 1. adım için:

> Onaylıyorum, başla

1. adımın commit'i ve sonraki adımlar için:

> pushla sadece

> kalan adımları sırayla yap her adımdan sonra commit ve push

Son istekle öğrenci, 2. adımdan itibaren adım adım onay yerine her adımın ayrı test edilip ayrı commit ve push edilmesini istedi. Gerçek Firebase projesini değiştiren işler yine ayrıca sorulur.

## Referans dokümanlar

- `docs/modules/01-account-session.md`: bu promptun ana kaynağı; akışlar, ekranlar, TS-01 – TS-17
- `docs/02-functional-requirements.md`: FR-AUTH-01 – FR-AUTH-09, 11. bölüm, AC-01, AC-02
- `docs/03-technical-architecture.md`: katmanlar, AR kuralları, hata mesajları
- `docs/04-database-design.md`: `users` alanları
- `docs/05-ui-ux-guidelines.md`: rotalar, ölçüler, form kuralları
- `docs/06-authentication-authorization.md`: AU-01, AU-06 – AU-13

## Prompt

### Amaç ve kapsam

PortföyCep'in hesap ve oturum modülünü modül dokümanına göre kodla. Modül bitince kullanıcı gerçek Firebase projesinde kaydolabilmeli, giriş yapabilmeli, oturumu korunmalı, profilini düzenleyip çıkabilmelidir.

Ofis kurma, davetler, `roles` koleksiyonu, alt menü ve bildirim zili **yazılmaz**.

Kod, `feature/setup` dalının ucundan açılan `feature/auth` dalında yazılır. Her seferinde yalnızca bir adım yapılır, sonucu gösterilir ve onay beklenir:

| Adım | Yazılacaklar | Senaryolar |
|---|---|---|
| 1 | `models/app_user.dart`, `models/user_role.dart`, `firestore.rules` içinde `users`, `rules_test/users.test.js` | TS-01 – TS-06 |
| 2 | `models/auth_account.dart`, `services/auth_service.dart`, `services/connectivity_service.dart`, `repositories/user_repository.dart`, `repositories/local_cache_repository.dart` ve testleri | TS-11 |
| 3 | `providers/session_state.dart`, `providers/session_provider.dart`, router koruması, giriş, kayıt, tamamlama ve parola sıfırlama ekranları, geçici ana sayfa | TS-07 – TS-14, TS-16 |
| 4 | Ana sayfa, `providers/email_verification_provider.dart`, doğrulama bandı, bağlantı uyarısı | – |
| 5 | Profil, ayarlar, `providers/theme_provider.dart`, `services/settings_service.dart`, çıkış | TS-14, TS-15 |
| 6 | `services/image_service.dart`, profil fotoğrafı | – |
| 7 | Android'de deneme, kayıtların tamamlanması | TS-15 |

Üçüncü adımdaki geçici ana sayfada yalnızca karşılama yazısı ve "Çıkış yap" bulunur; çıkışın tam hâli aynı adımda `SessionProvider` içinde yazılır. TS-17 ekran yazılan her adımda uygulanır.

### Veri modelleri ve koleksiyonlar

**`UserRole`** (enum): `customer`, `agent`, `office_owner`, `property_owner` değerleri ve Türkçe adları (AR-24).

**`AppUser`**: `id`, `fullName`, `email`, `phone`, `role`, `officeId`, `ownerIds`, `avatar`. `fromMap` ile okunur, `copyWith` ile değişir (AR-37). Bilinmeyen rol veya eksik zorunlu alan `AppException` verir; sessizce müşteri sayılmaz. `invitationId`, `consentAt` ve zaman alanlarını bu modülde hiçbir ekran kullanmadığı için modele konmaz.

**`AuthAccount`**: `uid`, `email`, `emailVerified`. `firebase_auth` tipi servis katmanından çıkmasın diye gereklidir (AR-01).

`users/{uid}` belgesi oluşturulurken `04`'teki bütün alanlar yazılır; boş olanlar `null`, `ownerIds` boş liste olur.

**`users` yazmaları transaction ile yapılır.** Normal yazma bağlantı kesilince kuyruğa girer, ekranı bekletir ve reddedilecek bir kaydı kısa süre varmış gibi gösterir. Transaction yalnızca sunucuda çalışır, bağlantı yoksa hata verir (AR-20). Kayıt transaction'ı belge zaten varsa hiçbir şey yazmaz; böylece tekrar denemek güvenlidir. Süre sınırı 15 saniyedir.

**Belgeyi dinleme:** `snapshots(includeMetadataChanges: true)` kullanılır. Repository üç sonuçtan birini verir: bulundu, sunucuda yok, yalnızca önbellekte bulunamadı. `includeMetadataChanges` olmadan "önbellekte yok" cevabının sonradan sunucuca doğrulandığı bildirilmez. Değişmeyen kullanıcı bilgisi ekranı yeniden çizdirmez.

### Ekranlar ve davranışlar

İçerik ve metinler modül dokümanının 4. ve 5. bölümündeki gibidir.

| Ekran | Dosya | Rota |
|---|---|---|
| SCR-01 | `screens/splash/splash_screen.dart` (hata durumu eklenir) | `/splash` |
| SCR-02 | `screens/auth/login_screen.dart` | `/login` |
| SCR-03 | `screens/auth/register_screen.dart`, `consent_dialog.dart` | `/register` |
| SCR-04 | `screens/auth/forgot_password_screen.dart` | `/forgot-password` |
| SCR-05 | `screens/home/home_screen.dart` | `/home` |
| SCR-30 | `screens/profile/profile_screen.dart` | `/profile` |
| SCR-31 | `screens/settings/settings_screen.dart` | `/settings` |

Ortak bileşenler: `widgets/busy_button.dart` (işlem sürerken kapanır ve gösterge döner), `widgets/phone_field.dart`, `widgets/password_field.dart`, `widgets/user_avatar.dart` (fotoğraf yoksa adın baş harfleri), `widgets/email_verification_banner.dart`.

- Kayıt sırasında belge yazılamazsa aynı ekran tamamlama hâline döner ve yazılmış ad ile telefon korunur.
- Onay kutusu işaretsiz gelir. İşaretlenmeden "Hesap oluştur" düğmesine basılırsa kutunun altında "Devam etmek için onaylayın." yazar.
- Parola alanları tarayıcı ve telefonun parola yöneticisiyle çalışır (`AutofillHints`). Klavyenin "ileri" tuşu sonraki alana geçer, sonuncusunda form gönderilir.
- Profilde "Kaydet" yalnızca değişiklik varken açıktır; başarılıysa "Profiliniz güncellendi." yazar.
- 600 dp ve üzerinde formlar en fazla 600 dp genişlikte ortalanır.
- Ana sayfada henüz olmayan modüllerin kartları ve düğmeleri gösterilmez (K25).

**Bilgilendirme metni:**

> PortföyCep bir üniversite ders projesidir.
>
> Hesabınız için adınızı, e-posta adresinizi, telefon numaranızı ve eklerseniz profil fotoğrafınızı saklarız. Bu bilgiler giriş yapmanız ve emlak ofisinin sizinle iletişim kurabilmesi için kullanılır.
>
> Bilgileriniz Google Firebase'in Almanya'daki (Frankfurt) veritabanında tutulur. Hesap ve giriş bilgileriniz Google'ın kimlik doğrulama hizmetinde saklanır; bu hizmet verileri başka ülkelerde de işleyebilir.
>
> Randevu istediğinizde veya teklif verdiğinizde adınızı ve telefonunuzu yalnızca ilanın danışmanı ve ofis sahibi görür. Emlak danışmanı olursanız adınız, telefonunuz ve fotoğrafınız ilanlarınızda herkese görünür. Bilgileriniz reklam için kullanılmaz ve satılmaz.
>
> Bilgilerinizi Profil ekranından düzeltebilirsiniz.

### İş kuralları

**Oturum (`SessionProvider`)**

- Durum `sealed` bir tiptir: `SessionUnknown`, `SessionUnreadable`, `SessionSignedOut`, `SessionProfileMissing`, `SessionSignedIn`. Unutulan durum derleme hatası verir.
- Authentication hesabı ve `users/{uid}` belgesi birlikte izlenir. Hesap değişirse eski dinleyici kapatılır; geç gelen eski cevap yok sayılır.
- Yalnızca "sunucuda yok" cevabı kaydı eksik sayar. "Önbellekte bulunamadı" ve dinleyici hatası "Okunamadı" durumudur.
- Kayıt sürerken hesap açılmış ama belge yazılmamış olur; işlem bitene kadar durum değişmez, ekran yer değiştirmez.
- Aynı işlem sürerken ikinci çağrı yok sayılır (AR-09).

**Çıkış ve önbellek (K20)**

- Sıra: dinleyiciyi kapat, oturumu sonlandır, önbelleği sil, "oturumsuz" durumuna geç. Yeni giriş, silme bitmeden başlayamaz.
- Oturum başka bir nedenle kapanırsa (hesap Console'dan kapatıldı, diğer Chrome sekmesinde çıkıldı) aynı temizlik yapılır.
- Android'de `terminate()` ve ardından `clearPersistence()` çağrılır. Uygulama oturumsuz açılınca Firestore henüz kullanılmadığı için yalnızca `clearPersistence()` yeterlidir.
- **Web'de ikisi de çağrılmaz.** `cloud_firestore` web'de diske yazmaz, veriyi bellekte tutar. Ayrıca kapatılan Firestore nesnesi web'de sayfa yenilenene kadar yeniden açılmaz; çağrılırsa çıkıştan sonra giriş bozulur.
- Silme başarısız olursa çıkış yine tamamlanır, hata yalnızca günlüğe yazılır.

**E-posta doğrulama**

- E-posta dili Türkçedir (`setLanguageCode('tr')`).
- 60 saniyelik sayaç ana sayfa ile profil arasında ortaktır ve kayıtta gönderilen ilk e-postayla başlar.
- "Doğruladım" düğmesi hesabı yeniler; doğrulanmışsa oturum bilgisi de zorla yenilenir. Doğrulanmamışsa "E-postanız henüz doğrulanmamış. Gelen kutunuzdaki bağlantıya dokunun." yazar.
- Uygulamaya geri dönüldüğünde aynı denetim sessizce yapılır, yalnızca adres doğrulanmamışken.

**Profil fotoğrafı**

- Kamera veya galeriden seçilir, JPEG'e çevrilir, konum bilgisi atılır. 256 pikselden başlanır; 20 KB'ın altına inene kadar önce kalite, sonra boyut düşürülür. İnmiyorsa "Fotoğraf küçültülemedi, başka bir fotoğraf seçin." gösterilir.
- Sınır burada 20 KB'dır, AR-25'teki 200 KB ilan fotoğrafı içindir. Servis sınırı parametre alır, portföy modülünde yeniden kullanılır.
- Seçimden vazgeçmek hata değildir. Fotoğraf kaldırılabilir.
- Android, kamera açıkken uygulamayı kapatabilir; açılışta `retrieveLostData()` ile kaybolan seçim alınır.

**Tema:** Sistem, Açık, Koyu. Cihazda saklanır, ilk ekrandan önce okunur, çıkışta silinmez. Okunamazsa sistem teması kullanılır.

### Yetkilendirme

`firestore.rules` içindeki `users` bölümü modül dokümanının 7. bölümünü uygular:

| İşlem | Koşul |
|---|---|
| `get` | `request.auth.uid == uid` |
| `list`, `delete` | Kapalı |
| `create` | Kendi kimliği; alan listesi tam olarak `04`'teki alanlar (`hasOnly` ve `hasAll`); `role` `customer`; `officeId`, `invitationId`, `avatar` `null`; `ownerIds` boş liste; `email` oturumdaki adresin küçük harfli hâli; `consentAt`, `createdAt`, `updatedAt` `request.time` |
| `update` | Kendi kimliği; değişen alanlar yalnızca `fullName`, `phone`, `avatar`, `updatedAt` (AU-07); `updatedAt` `request.time` |

- Ortak denetim: ad metin, başında ve sonunda boşluk yok, 3–60 karakter; telefon `^05[0-9]{9}$`; fotoğraf `null` veya en fazla 20 × 1024 bayt (AU-09).
- Kurallar başka belge okumaz; okuma çağrısı sayısı sıfırdır (AU-12).
- Rota tablosunda her rotanın izinli rolleri yazılır (AR-11). Yönlendirme kararı, ekran açmadan denenebilen ayrı bir işlevdir. Yetkisiz rotada ana sayfa açılır ve "Bu sayfaya erişiminiz yok." bir kez gösterilir.
- Uygulamadaki denetim yalnızca kullanım kolaylığıdır; güvenliği kurallar sağlar.

Kurallar gerçek Firebase projesine üçüncü adımda, öğrencinin onayıyla gönderilir.

### Hata yönetimi ve validasyon

- Alan kuralları `core/utils/validators.dart` içindedir, yeniden yazılmaz. Giriş formunda parolanın yalnızca boş olmadığına bakılır.
- Doğrulama alandan çıkınca yapılır; düğmeye basınca ilk hatalı alana gidilir. Sunucu hatası formu silmez.
- İnternet yoksa kayıt, giriş ve kaydetme başlatılmaz; "İnternet bağlantısı kurulamadı." gösterilir. Çıkış internetsiz de çalışır.
- Şu kodlar hata çevirisine ve `03`'ün 7. bölümündeki tabloya eklenir:

| Kod | Mesaj |
|---|---|
| `invalid-email` | Geçerli bir e-posta adresi yazın. |
| `weak-password`, `password-does-not-meet-requirements` | Parola en az 8 karakter olmalı, bir harf ve bir rakam içermeli. |
| `user-disabled` | Bu hesap kapatılmış. |
| Süre aşımı | İnternet bağlantısı kurulamadı. |

- Parola sıfırlamada `user-not-found` başarı sayılır; diğer hatalar gösterilir.
- Günlüğe e-posta, ad, telefon veya `uid` yazılmaz (AR-15).

**Firebase Console ayarları (üçüncü adım):** Firebase'in kendi parola sınırı 6 karakterdir ve parola sıfırlama sayfası uygulamanın dışındadır; oradan daha zayıf bir parola konabilir. Ücretsiz planda izin veriliyorsa Console'daki parola politikası 8 karakter ve rakam zorunlu olacak biçimde açılır. "En az bir harf" koşulu orada seçilemez, yalnızca formda kalır. E-posta adresi yoklamaya karşı korumanın açık olduğu da kontrol edilir. Ayar değiştirilmeden önce öğrenciye sorulur.

### Diğer modüllerle ilişkiler

- `SessionProvider` sonraki bütün modüllere `uid`, rol ve ofis bilgisini verir.
- 4B, `users` kurallarına rol geçişlerini ekler ve doğrulanmış e-posta bilgisini kullanır. Profil güncellemesi o modülde danışman kartını da aynı işlemde günceller; repository tek yöntemle güncellediği için ekran değişmez.
- `default_closed.test.js` içindeki kapalı listeden `users/u1` çıkarılır; diğer koleksiyonlar kapalı kalır.
- `ImageService` portföy modülünde, `ConnectivityService` bütün yazma ekranlarında kullanılır.

### Kodlama standartları

- AR-01 – AR-15 ve AR-35 – AR-40 geçerlidir. Yeni paket eklenmez; gerekli paketlerin hepsi projede vardır.
- Servis ve repository'ler Firebase başlatıldıktan sonra kurulup `MultiProvider` ile verilir (AR-05). `StartupGate` bu yüzden hazırlanan bağımlılıkları alt ağaca aktaracak biçimde güncellenir; başlatma hatası ekranı aynen kalır.
- Ekranlar metin ve düzenden sorumludur; kayıt, giriş ve çıkış sırası provider'dadır.
- `rules_test/` içinde artık iki dosya olacağı ve ikisi de aynı emülatör verisini sildiği için testler `--test-concurrency=1` ile sırayla çalıştırılır.
- Her adımın sonunda `dart format`, `flutter analyze` ve `flutter test` hatasız olmalıdır.

### Beklenen test senaryoları

Senaryoların tam metni modül dokümanının 9. bölümündedir. Test adı senaryo numarasını içerir.

| Senaryo | Nasıl denenir |
|---|---|
| TS-01 – TS-06 | `rules_test/users.test.js`, emülatörde. Her reddedilen isteğin geçen eşi vardır (AU-13). |
| TS-07, TS-08, TS-10, TS-16 | Provider ve ekran testleri, sahte servislerle |
| TS-09 | Repository'nin üç sonucu ve `SessionProvider` ayrı ayrı |
| TS-11 | `AuthService` testi |
| TS-12, TS-13 | Yönlendirme işlevinin birim testi ve router ekran testi |
| TS-14 | Router ekran testi; ayrıca elle |
| TS-15 | Çıkış sırasının testi; ayrıca Chrome'da ve Android'de elle |
| TS-17 | Her ekran 360 dp genişlik ve 1,3 kat yazıyla |

Ek testler:

- `AppUser` bilinmeyen rolde ve eksik alanda hata verir.
- Kayıt transaction'ı ikinci kez çağrılınca var olan belgeyi değiştirmez.
- Önbellek silme hatası çıkışı engellemez; web'de silme çağrılmaz.
- Doğrulama sayacı 60 saniye dolmadan yeniden göndermez.
- Fotoğraf servisi sınıra inene kadar küçültür, inemezse hata verir.

### Kabul kriterleri

- TS-01 – TS-17 geçer, GitHub Actions'ın iki işi de yeşildir.
- Gerçek Firebase projesinde kayıt, çıkış, yeniden giriş ve sayfa yenilenince oturumun korunması Chrome'da görülmüştür.
- Rolünü uygulama dışından değiştirmeyi deneyen istek backend tarafından reddedilir (AC-02).
- Modül Android'de de denenmiştir.
- Dokümanlar kodun son hâliyle aynıdır.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|
| 1 | "spama ya da normale mail gelmedi" ve "Hadi be. Devam et, kalan işleri yap. Commit at her seferinde." | Kayıttaki gönderim başarısız olsa bile bant "gönderdiğimiz bağlantı" diyordu. Eklenen spam hatırlatması küçük ekranda öteki içeriği aşağı ittiği ve iki test kaldığı için geri alındı. E-postanın neden gelmediği bulunamadı. | `lib/widgets/email_verification_banner.dart` |

## Sonuç ve inceleme

Kod adımları bittikçe doldurulur.

- **Promptu yazarken bulunan:** Kurulu paketlerin kaynak kodu okundu. `cloud_firestore_web` 5.10.0 kapatılan Firestore nesnesini yeniden açmıyor; çıkışta önbellek silme bu yüzden yalnızca Android'de yapılacak.
- **Öğrenci incelemesi:** Prompt 2026-12-28 tarihinde onaylandı: "Onaylıyorum, başla".

**Adım 1: Kullanıcı modeli ve `users` kuralları (2026-12-28)**

- **Üretilen:** `lib/models/user_role.dart`, `lib/models/app_user.dart`, `test/models/app_user_test.dart`, `firestore.rules` içinde `users` bölümü, `rules_test/users.test.js`.
- **Değişen:** `users/u1`, `default_closed.test.js` içindeki kapalı listeden çıkarıldı. `rules_test/package.json` testleri sırayla çalıştırıyor.
- **İncelemede bulunan:** Modelin ilk hâlinde `officeId` veya `avatar` yanlış tipteyse `AppException` yerine ham Dart hatası çıkıyordu. Testler yakaladı, model düzeltildi.
- **Test:** `dart analyze` uyarısız, 59 uygulama testinin hepsi geçti. 107 kural testinin hepsi bilgisayardaki Firestore emülatöründe (1.19.8, Java 21) geçti; emülatör öğrencinin onayıyla çalıştırıldı. GitHub Actions'ta da (`ecdfa3c`) iki iş geçti.
- **Testlerin denetimi:** Geçici bir kopyada 25 kural koşulu tek tek bozuldu, 24'ünü testler yakaladı. Yakalanmayan `hasAll` koşulu tek başına fark yaratmıyor: eksik alanı diğer koşullar da reddediyor. Koşul ek önlem olarak bırakıldı.
- **Yapılmayan:** Kurallar gerçek Firebase projesine gönderilmedi; 3. adımda sorulacak.

**Adım 2: Servisler ve repository (2026-12-29)**

- **Üretilen:** `AuthAccount`, `AuthService`, `ConnectivityService`, `UserRepository`, `LocalCacheRepository`, `core/constants/collections.dart` ve testleri.
- **Değişen:** Yeni hata kodları `error_mapper.dart` ve `03`'teki tabloya eklendi. `main.dart` e-posta dilini Türkçe yapıyor.
- **Prompttan ayrılan:** `deadline-exceeded` kodu promptta yoktu; Android'de süresi dolan transaction bu kodu verdiği için bağlantı hatası sayıldı.
- **İncelemede bulunan:** Belge izleme testi ilk çalıştırmada kaldı. Neden kod değil, sahte Firestore'un transaction yazmasını beklemeden dönmesiydi; test yazmanın bitmesini bekliyor.
- **Test:** `dart analyze` uyarısız, 87 uygulama testinin hepsi geçti. Kurallar değişmediği için kural testleri bilgisayarda çalıştırılmadı.

**Adım 3: Oturum, yönlendirme ve giriş ekranları (2026-12-29)**

- **Üretilen:** `SessionProvider` ve `SessionState`; `core/router/session_redirect.dart`; giriş, kayıt, tamamlama ve parola sıfırlama ekranları; bilgilendirme metni; hesap okunamadı ekranı; geçici ana sayfa. Ortak bileşenler: `FormPage`, `BusyButton`, `EmailField`, `PasswordField`, `PhoneField`.
- **Değişen:** `StartupGate` hazırlanan servisleri alt ağaca aktarıyor; `main.dart` servisleri kuruyor.
- **Prompttan ayrılan:** Giriş ve kayıt ekranları birbirinin üstüne açılmak yerine yer değiştiriyor, geri tuşu ayrıca yönetiliyor. Amaç, kayıt yarım kalınca ekranın ve yazılan bilgilerin kaybolmaması. Hesap okunamadı ekranı ayrı dosyada (`session_splash_screen.dart`), çünkü `SplashScreen` oturum bilgisi hazır olmadan da kullanılıyor.
- **İncelemede bulunan:** İlk çalıştırmada yedi test kaldı. Nedenleri uygulama kodu değil testlerdeydi: sahte arka uç, gerçek Firestore gibi belgenin son hâlini yeni dinleyiciye vermiyordu ve bir test beklenen durum listesini eksik yazmıştı. Sahte arka uç düzeltildi.
- **Test:** `dart analyze` uyarısız, 129 uygulama testinin hepsi geçti. Web derlemesi 360 × 640 boyutunda açıldı: oturumsuz `/home` girişe yönlendi, giriş ve kayıt ekranları koyu temada doğru göründü, konsolda hata yok.
- **Denenmeyen:** Gerçek hesapla kayıt ve giriş. Bunun için `users` kurallarının gerçek projeye gönderilmesi gerekiyor.

**Adım 4: Ana sayfa ve e-posta doğrulama (2026-12-29)**

- **Üretilen:** `EmailVerificationProvider`, `ConnectivityProvider`; doğrulama bandı, `UserAvatar`, giriş yapılmış sayfaların ortak düzeni (`screens/shared/signed_in_page.dart`); ana sayfanın asıl hâli.
- **Değişen:** `AuthService` son doğrulama e-postasının gönderildiği zamanı bellekte tutuyor; 60 saniyelik bekleme bu yüzden kayıttaki ilk e-postayla başlıyor ve ekranlar arasında ortak.
- **İncelemede bulunan:** Test, projede doğrudan ekli olmayan `fake_async` paketini kullanıyordu; paket eklenmedi, test Flutter'ın kendi saatiyle yeniden yazıldı.
- **Test:** `dart analyze` uyarısız, 142 uygulama testinin hepsi geçti.
- **Denenmeyen:** Gerçek e-postanın gelmesi ve bağlantısının çalışması; kurallar gönderilince denenecek.

**Adım 5: Profil, ayarlar ve tema (2026-12-29)**

- **Üretilen:** Profil ekranı (SCR-30) ve `ProfileProvider`; ayarlar ekranı (SCR-31), `ThemeProvider` ve `SettingsService`; ortak `FullNameField` ve `ReadOnlyField` alanları.
- **Değişen:** Çıkış düğmesi ana sayfadan ayarlara taşındı. Tema ilk ekrandan önce okunuyor. `FormPage` üst çubuk düğmesi ve bağlantı uyarısı gösterebiliyor. Kayıt ekranı yeni ortak alanları kullanıyor.
- **İncelemede bulunan:** İlk denemede yönlendirme dosyasında bir virgül eksikti, uygulama derlenmedi; düzeltildi.
- **Test:** `dart analyze` uyarısız, 152 uygulama testinin hepsi geçti.
- **Denenmeyen:** Profil ve ayarlar ekranları tarayıcıda gözle görülmedi, çünkü açılmaları için gerçek hesapla giriş gerekiyor.

**Adım 6: Profil fotoğrafı (2026-12-29)**

- **Üretilen:** `ImageService` (seçme, küçültme, Android'de kaybolan seçimi geri alma) ve profil ekranındaki fotoğraf seçenekleri. Fotoğraf, "Kaydet" düğmesine basılınca öteki bilgilerle birlikte yazılıyor.
- **Prompttan ayrılan:** Kaybolan seçim uygulama açılışında değil, profil ekranı açılınca geri alınıyor; fotoğrafın ait olduğu form orada. Tarayıcıda "Fotoğraf çek" seçeneği gösterilmiyor, çünkü galeriyle aynı dosya penceresini açıyor.
- **Eklenen:** Fotoğraf, küçültmeden önce en fazla 1600 piksel olarak alınıyor; Android'deki küçültme paketi çok büyük fotoğrafı tümüyle belleğe açıyor.
- **İncelemede bulunan:** Bir test, kayıt mesajı "Kaydet" düğmesinin üstünü kapatmışken düğmeye bastığı için kaldı. Uygulama değişmedi, test mesajın kapanmasını bekliyor.
- **Test:** `dart analyze` uyarısız, 163 uygulama testinin hepsi geçti. Küçültme ayrıca geçici bir sayfayla gerçek Chrome'da denendi: 917 KB'lık resim 19 KB'lık JPEG oldu (341 × 256), resim olmayan dosya hata verdi.
- **Denenmeyen:** Android'de kamera, galeri ve kaybolan seçim.

**Kuralların gerçek projeye gönderilmesi (2026-12-29)**

- **Öğrenci isteği:** "kalan adımları sırayla yap her adımdan sonra commit ve push" (3–6. adımlar) ve "Kuralları gönder".
- **Yapılan:** `firestore.rules`, `firebase deploy --only firestore:rules` ile `portfoycep` projesine gönderildi. Dosya, 1. adımda 107 kural testinden geçen hâliyle aynıdır.
- **Denetim:** Oturum açmadan `users` okuma, listeleme ve yazma ile `offices` okuma isteklerinin dördü de gerçek projede reddedildi (403).
- **Denenmeyen:** Gerçek hesapla kayıt ve giriş; öğrenci Chrome'da deneyecek.
