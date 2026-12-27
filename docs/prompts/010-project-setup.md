# P-010: Proje kurulumu

| | |
|---|---|
| **Tarih** | 2026-12-22 |
| **Aşama** | Kurulum |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Prompt onaylandı; A ve C bitti, B sürüyor |
| **Çıktı** | Flutter projesi, `lib/core/`, `lib/app.dart`, `lib/main.dart`, `test/`, `rules_test/`, `firestore.rules`, `.github/workflows/ci.yml` |

## Öğrenci isteği

> Onaylıyorum

Bu istek, yapay zekânın "06'yı K19–K21 ile birlikte onaylıyor musun, kuruluma geçeyim mi?" sorusuna cevaptır. Aşağıdaki detaylı promptu yapay zekâ yazdı, öğrenci 2026-12-23 tarihinde onayladı:

> Onaylıyorum, başla

Bölüm B'nin Firebase Console adımları için 2026-12-26 tarihinde verilen istekler:

> bu adımları yanda devral ve haller

> Frankfurt'ta oluştur

B1 ve B2 adımları için:

> Pushla ve başla

B4 adımı için:

> Pushla ve B4'e geç

> amulatorde ben deneyeceğim sne değil

B5 adımı için:

> B5'e başla

B6 adımı için:

> B6'ya başla

> evet ardından uygulamaya bak dogru calısıyor mu

> Arka planda çalıştır

## Referans dokümanlar

- `docs/03-technical-architecture.md`: paketler, katmanlar, klasör yapısı, AR-01 – AR-40
- `docs/05-ui-ux-guidelines.md`: rotalar, menüler, renkler, ölçüler, ekran boyutları
- `docs/06-authentication-authorization.md`: AU-06 (varsayılan kapalı kurallar)
- `CONTRIBUTING.md`: dallar ve commit kuralları

## Prompt

### Amaç ve kapsam

PortföyCep'in çalışan boş iskeletini kur. Bu aşamanın sonunda uygulama Android'de açılmalı, Firebase'e bağlanmalı, temaları ve yönlendirmesi çalışmalıdır. İş kuralı, model, repository ve gerçek ekran içeriği **yazılmaz**; bunlar 4. aşamadan itibaren modül promptlarıyla gelir.

Çalışma `feature/setup` dalında yapılır.

### Bölüm A: Yerel iskelet (Firebase projesi gerektirmez)

1. Var olan repo içinde, yalnızca Android platformuyla Flutter projesi oluştur. Paket adı `portfoycep`, uygulama kimliği `com.portfoycep.app`, görünen ad `PortföyCep`. README ve `docs/` değişmesin.
2. `03`'ün 2. bölümündeki paketleri aynı sürümlerle ekle. Tabloda olmayan paket ekleme.
3. `analysis_options.yaml` dosyasını AR-36'ya göre ayarla.
4. `.gitattributes` ile metin dosyalarında LF satır sonu kullan. `.gitignore` servis hesabı anahtarını, imza dosyalarını ve hata günlüklerini dışarıda bırak.
5. Şunları yaz:
   - `core/theme/`: `05`'in 7. bölümündeki açık ve koyu renkler, durum etiketi renkleri (`ThemeExtension`), ölçüler
   - `core/errors/`: `AppException` ve Firebase hata kodlarını `03`'ün 7. bölümündeki Türkçe mesajlara çeviren işlev
   - `core/utils/`: para, tarih, alan ve telefon biçimleri (`05`, 9. bölüm); alan doğrulama işlevleri (`02`, 11. bölüm)
   - `core/router/`: rota adları ve geçici açılış ekranı. Rol koruması 4. aşamada eklenir.
   - `core/state/view_state.dart` ve `widgets/state_view.dart` (AR-07, AR-08)
   - `widgets/status_chip.dart`, `widgets/confirm_dialog.dart`, `widgets/offline_banner.dart`
   - `app.dart`: `MaterialApp.router`, Türkçe dil, açık ve koyu tema
6. `test/architecture_test.dart` ile AR-01'i denetle.

### Bölüm B: Firebase bağlantısı

1. Firebase CLI'yi güncelle, FlutterFire CLI'yi kur.
2. Öğrencinin açtığı Firebase projesine Android uygulamasını kaydet ve `firebase_options.dart` dosyasını üret (AR-29).
3. Authentication'da yalnızca e-posta ve parola yöntemini aç. Firestore'u `europe-west3` bölgesinde oluştur (AR-31).
4. `firestore.rules`: bütün erişim kapalı (AU-06). `firestore.indexes.json`: boş liste ve `04`'ün 9. bölümündeki dizin kapatmaları.
5. `USE_EMULATOR` seçeneğini ekle (AR-30).
6. `rules_test/` altında, oturumsuz ve oturumlu erişimin reddedildiğini gösteren ilk kural testlerini yaz.

Bölge seçimi geri alınamaz; Firestore oluşturulmadan önce öğrencinin onayı alınır. Gerçek projeye kural gönderilmeden önce de sorulur.

### Bölüm C: Sürekli entegrasyon

GitHub Actions, her push ve pull request'te `flutter analyze`, `flutter test` ve kural testlerini çalıştırsın (AR-34). Flutter sürümü 3.47.5 olarak sabitlensin.

### Hata yönetimi

- Firebase başlatılamazsa uygulama kapanmaz; Türkçe hata ve "Tekrar dene" düğmesi gösterir.
- Bilinmeyen hata kodu genel mesaja çevrilir, teknik ayrıntı yalnızca hata ayıklama günlüğüne yazılır.

### Beklenen test senaryoları

- Para, tarih, alan ve telefon biçimleri `05`'teki örneklerle aynı sonucu verir.
- Her doğrulama kuralı sınır değerlerinde denenir: 9, 10, 80 ve 81 karakterlik başlık gibi.
- `03`'teki her hata kodu doğru mesaja, bilinmeyen kod genel mesaja çevrilir.
- `StateView` yükleniyor, boş, hata ve veri durumlarını gösterir; "Tekrar dene" düğmesi çalışır.
- `StatusChip` her durumda simge ve metin gösterir.
- Tema renk çiftleri en az 4,5:1 kontrast sağlar.
- Bileşenler 360 dp genişlikte ve 1,3 kat yazı boyutunda taşmaz.
- Mimari test, kurala aykırı bir import eklendiğinde kalır.

### Kabul kriterleri

- `flutter analyze` uyarısız, bütün testler geçiyor.
- Uygulama Android cihazda veya sanal cihazda açılıyor.
- Uygulama gerçek Firebase projesine ulaşıyor: kapalı kurallar nedeniyle `permission-denied` cevabı alınması bağlantının kanıtıdır.
- GitHub Actions yeşil.
- Repoda gizli anahtar yok.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|
| 1 | "emulator sıkıntı veriyor emulator değil chrımeden acarız" | `flutter run` sanal cihazı bulamadı, denemeler Chrome'da yapılacak (K22) | `web/`, `lib/firebase_options.dart`, `firebase.json`, `01`, `03`, `README.md` |

## Sonuç ve inceleme

### Bölüm A ve C (2026-12-23)

- **Üretilen:** Android projesi, `lib/core/`, `lib/widgets/`, açılış ekranı, `test/`, `.github/workflows/ci.yml`.
- **Prompttan sapma:** `ViewState`, `providers/` yerine `core/state/` altına kondu. `StateView` bu tipi kullanıyor, `widgets/` ise `providers/` katmanını kullanamaz. `03`'teki klasör yapısı ve bu prompt güncellendi.
- **CI kapsamı:** Biçim denetimi (`dart format`) eklendi. Kural testleri `rules_test/` ile birlikte Bölüm B'de eklenecek.
- **İncelemede bulunan:** İlk çalıştırmada onay penceresinin iki testi kaldı. Hata testteydi: düğmeyi bulan arama hiçbir düğmeyle eşleşmiyordu. Test düzeltildi, uygulama kodu değişmedi.
- **Elle yapılan değişiklik:** Yok.
- **Test:** `flutter analyze` uyarısız, 43 testin hepsi geçti; GitHub Actions'ta da geçti. Bir bileşene bilerek `cloud_firestore` importu eklendi, mimari test kaldı; import geri alındı.
- **Cihazda deneme:** Debug APK derlendi, Android 15 sanal cihaza yüklendi. Açılış ekranı açık ve koyu temada doğru göründü, günlükte uygulama hatası yok. Kapatıp açınca ilk ekranın gelmesi 26 saniye sürdü. Cihaz yeni açılmıştı ve derleme hata ayıklama modundaydı; süre release derlemesinde ayrıca ölçülecek.

### Bölüm B (sürüyor)

**Firebase Console adımları (2026-12-26):** Yapay zekâ, öğrencinin açtığı oturumda, onun isteğiyle yaptı.

- **Yapılan:** `portfoycep` projesi ücretsiz planda oluşturuldu. Yalnızca e-posta ve parola girişi açıldı. Firestore, konum için öğrencinin onayı alındıktan sonra `europe-west3` bölgesinde oluşturuldu.
- **Kapalı bırakılan:** Google Analytics, Gemini, e-posta bağlantısıyla giriş ve ücretli plan isteyen yedekleme.
- **Prompttan sapma:** Projeyi öğrenci açacaktı; sihirbazı başlattı, kalanını yapay zekâya devretti.
- **Test:** Firebase CLI konumu `europe-west3` olarak gösterdi. Oturumsuz okuma isteği `PERMISSION_DENIED` (403) cevabı aldı. Uygulamanın kendisi henüz bağlanmadı.

**B1 ve B2 (2026-12-26):**

- **Araçlar:** Firebase CLI 13.32.0'dan 16.0.1'e güncellendi, FlutterFire CLI 1.5.0 kuruldu.
- **Üretilen:** `com.portfoycep.app` Firebase'e kaydedildi. FlutterFire CLI `lib/firebase_options.dart`, `android/app/google-services.json` ve `firebase.json` dosyalarını üretti, iki Gradle dosyasına `google-services` eklentisini ekledi. Dosyalar elle değiştirilmedi.
- **İncelemede bulunan:** Üretilen dosyalarda özel anahtar yok. Uygulama Firebase'i henüz başlatmıyor; bu B5'te yapılacak.
- **Test:** `flutter analyze` uyarısız, 43 testin hepsi geçti. Debug APK yeni ayarlarla derlendi. Bu adımda cihazda deneme yapılmadı; bağlantı B5'ten sonra cihazda denenecek.

**B4 (2026-12-26):**

- **Üretilen:** `firestore.rules` bütün erişimi kapatır (AU-06). `firestore.indexes.json` içinde dizin listesi boştur, `04`'ün 9. bölümündeki alanların otomatik dizini kapatılır (7 alan).
- **Eklenen:** `firebase.json` dosyasına kural ve dizin dosyalarının yolu ile emülatör portları yazıldı (Firestore 8080, Authentication 9099).
- **Test:** Öğrenci emülatörde kendisi deneyecek, sonuç bekleniyor. Yapay zekânın başlattığı deneme, öğrencinin isteğiyle sonuç alınmadan durduruldu.
- **Gerçek proje:** Kural ve dizin dosyaları gönderilmedi.

**B5 (2026-12-27):**

- **Üretilen:** `main.dart` Firebase'i başlatır ve `USE_EMULATOR` seçilirse yerel emülatörlere bağlanır (AR-30). `lib/screens/splash/startup_gate.dart` başlatma sürerken açılış ekranını, hata olursa Türkçe mesajı ve "Tekrar dene" düğmesini gösterir.
- **Eklenen:** Emülatörler şifresiz HTTP kullandığı için `android/app/src/debug/AndroidManifest.xml` buna izin verir. İzin yalnızca hata ayıklama derlemesindedir.
- **Test:** `dart analyze` uyarısız. 3 yeni testle birlikte 46 testin hepsi geçti: başlatma sürerken açılış ekranı, hatadan sonra yeniden deneme, Firebase dışı hata. Debug APK derlendi; internet izni ve HTTP ayarı APK içinde doğrulandı.
- **Denenmeyen:** Uygulama cihazda çalıştırılmadı; denemeyi öğrenci yapacak. Başlatma tek başına sunucuya istek göndermez, bu yüzden gerçek projeye ulaşıldığı henüz kanıtlanmadı.

**Chrome desteği (2026-12-27, düzeltme 1):**

- **Üretilen:** `web/` klasörü oluşturuldu, web uygulaması Firebase'e kaydedildi. Uygulama adı, açıklaması ve renkleri `web/` içinde elle düzenlendi.
- **İncelemede bulunan:** `flutter create`, `pubspec.lock` içinde bir paketi kendiliğinden yükseltti; geri alındı. `.metadata` içinden Android satırını sildi; geri eklendi.
- **Bağlantı kanıtı:** Uygulamanın web derlemesi tarayıcıda açıldı. Firestore'a gönderilen okuma isteği gerçek projeden `permission-denied` cevabı aldı. İstek tarayıcı konsolundan gönderildi, uygulama kodunda böyle bir istek yok.
- **Test:** `dart analyze` uyarısız, 46 testin hepsi geçti.
- **Denenmeyen:** Firebase'li sürüm Android'de henüz çalıştırılmadı, yalnızca APK'sı derlendi.

**B6 (2026-12-27):**

- **Üretilen:** `rules_test/default_closed.test.js`: 23 koleksiyon ve tasarımda olmayan bir koleksiyon için beş işlem (tek okuma, liste, oluşturma, güncelleme, silme) oturumsuz ve e-postası doğrulanmış kullanıcıyla denenir, hepsinin reddedilmesi beklenir (AU-06). Aynı istekler kurallar kapalıyken geçmelidir (AU-13). Toplam 15 test.
- **CI:** GitHub Actions'a `rules` işi eklendi.
- **Test:** GitHub Actions'taki ilk çalıştırmada (`8601758`) `rules` işi kaldı. Öğrencinin onayıyla bilgisayarda çalıştırılınca neden görüldü: Firebase CLI 16 Java 25 istiyor, CI'da Java 21 yazılıydı; testler hiç başlamamıştı.
- **Düzeltme:** CI'da Java 25 ve `setup-java@v5` kullanıldı. Düzeltmeden sonra (`c15cdb5`) `rules` ve `flutter` işlerinin ikisi de geçti.
- **Bilgisayardaki sonuç:** Firestore emülatörü 1.19.8 ve Java 21 ile, CLI kullanılmadan 15 testin 15'i geçti. Kural geçici bir kopyada giriş yapmış herkese açılınca beklenen 5 test kaldı; testler yanlış açılan kuralı yakalıyor.
- **Uygulama denemesi:** Profil derlemesi tarayıcıda açıldı. Açılış ekranı açık ve koyu temada, 360 × 640 boyutunda doğru göründü. Hatalı adres "Bu sayfa bulunamadı." mesajını gösterdi, "Ana sayfaya dön" düğmesi çalıştı.
- **İncelemede bulunan:** `flutter run` terminalinde metni boş, tekrarlayan `@firebase/auth` satırları çıktı. Tarayıcı kopyasında tekrarlanmadı. Kütüphane koduna göre en olası kaynak sekmeler arası oturum eşitleme uyarısıdır; giriş modülünde yeniden bakılacak.

**Kalan:** Android'de deneme.
