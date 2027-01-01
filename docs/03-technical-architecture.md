# 03 – Teknik Mimari

| | |
|---|---|
| **Durum** | Onaylandı |
| **Prompt** | [P-005](prompts/005-technical-architecture.md) |
| **Dayandığı dokümanlar** | [01 – Proje Genel Bakış](01-project-overview.md), [02 – Fonksiyonel Gereksinimler](02-functional-requirements.md) |

Bu doküman bütün kod promptlarının uyacağı teknik kuralları tanımlar. Kurallar `AR-01` biçiminde numaralıdır; kod promptları ve incelemeler bu numaralara atıf yapar.

## 1. Genel yapı

```
Ekran / Widget
      │  kullanıcı işlemi        ▲ durum
      ▼                          │
Provider (ChangeNotifier)
      │                          ▲ model veya AppException
      ▼                          │
Repository ───────────► Cloud Firestore ◄── Security Rules
      │
Service ──────────────► Firebase Authentication, kamera/galeri, bağlantı durumu,
                        yerel e-posta sunucusu (tool/mailer)
```

Veriye erişen sunucu kodu yoktur (K4). Yetki ve veri doğruluğu Firestore Security Rules ile korunur; uygulamadaki kontroller yalnızca kullanıcı deneyimi içindir.

Tek sunucu, davet e-postasını gönderen `tool/mailer` betiğidir (K36). Firestore'a kullanıcının kendi oturum anahtarıyla bağlanır, bu yüzden o da güvenlik kurallarına tabidir. Kapalı olması hiçbir kaydı etkilemez (K37).

## 2. Teknolojiler ve paketler

| Paket | Sürüm | Kullanım |
|---|---|---|
| Flutter / Dart | 3.47.5 / 3.13.4 | Uygulama |
| `firebase_core` | ^5.3.0 | Firebase bağlantısı |
| `firebase_auth` | ^7.2.0 | Kimlik doğrulama |
| `cloud_firestore` | ^7.3.0 | Veritabanı |
| `provider` | ^6.1.6 | Durum yönetimi ve bağımlılık aktarımı |
| `go_router` | ^18.2.1 | Yönlendirme ve ekran koruması |
| `flutter_localizations`, `intl` | SDK, ^0.20.3 | Türkçe tarih, sayı ve para biçimi |
| `image_picker` | ^1.2.4 | Kamera ve galeriden fotoğraf |
| `flutter_image_compress` | ^2.5.1 | Fotoğraf küçültme |
| `connectivity_plus` | ^7.3.2 | Bağlantı durumu |
| `shared_preferences` | ^2.5.6 | Tema tercihi |
| `fl_chart` | ^1.3.2 | Rapor grafikleri |
| `http` | ^1.7.0 | Yerel e-posta sunucusuna istek |

Geliştirme paketleri: `flutter_lints` ^6.0.0, `mocktail` ^1.0.5, `fake_cloud_firestore` ^4.5.0, `firebase_auth_mocks` ^0.16.0.

`tool/seed/` klasöründeki kurulum betiği `firebase-admin` 14.7.0 kullanır (K31); uygulamaya girmez.

`tool/mailer/` klasöründeki e-posta sunucusu `nodemailer` 11.4.1 kullanır (K36); uygulamaya girmez.

Yeni paket eklemek bu tablonun güncellenmesini gerektirir.

`flutter_image_compress` derlemede Kotlin Gradle Plugin uyarısı verir: paket güncellenmezse ileriki Flutter sürümlerinde derlenmeyecektir. Proje Flutter 3.47.5 sürümünde kalacağı için bugün engel değildir; Flutter yükseltilmeden önce kontrol edilir.

### Seçim gerekçeleri

| Karar | Seçilen | Vazgeçilen | Neden |
|---|---|---|---|
| Durum yönetimi | Provider | Riverpod, Bloc | Bu ölçek için yeterli; daha az kavram ve kod gerektirir |
| Yönlendirme | go_router | Navigator 1.0 | Oturum ve rol kontrolü tek yerde yapılır |
| Model kodu | Elle yazılan `fromMap` / `toMap` | freezed, json_serializable | Kod üretme adımı yok, okunması kolay |
| Backend | Doğrudan Firestore | Vercel üzerinde REST API | K4; sunucu yazmadan gerçek zamanlı veri ve backend yetkilendirmesi sağlar |

## 3. Katmanlar

| Klasör | Sorumluluk | Kullanabileceği katmanlar |
|---|---|---|
| `screens/` | Sayfalar, form denetleyicileri | `providers`, `widgets`, `models`, `core` |
| `widgets/` | Birden fazla ekranda kullanılan bileşenler | `models`, `core` |
| `providers/` | Ekran durumu, kullanıcı işlemlerinin sırası | `repositories`, `services`, `models`, `core` |
| `repositories/` | Firestore okuma ve yazma, iş kuralı içeren toplu işlemler | `models`, `core` |
| `services/` | Authentication, fotoğraf seçme ve küçültme, bağlantı durumu, davet e-postası isteği | `models`, `core` |
| `models/` | Değişmez veri sınıfları, enumlar | `core` |
| `core/` | Tema, router, hata sınıfları, doğrulama, biçimlendirme | Aşağıdaki istisna dışında hiçbiri |

`core/router/` istisnadır; ekranları ve oturum provider'ını kullanabilir.

- **AR-01** `cloud_firestore` yalnızca `repositories/`, `models/` ve `main.dart` içinde; `firebase_auth` yalnızca `services/` ve `main.dart` içinde import edilir. Modeller Firestore'dan yalnızca veri tiplerini (`Timestamp`, `Blob`) kullanır.
- **AR-02** Repository ve service sınıfları Firebase nesnesini kurucudan alır, içeride `FirebaseFirestore.instance` çağırmaz. Böylece testte sahtesi verilebilir.
- **AR-03** `BuildContext` provider, repository ve service katmanlarına geçirilmez.
- **AR-04** AR-01 `test/architecture_test.dart` ile denetlenir; test, dosyalardaki import satırlarını tarar.

## 4. Klasör yapısı

```
lib/
├── main.dart               # Firebase başlatma, bağımlılıkların kurulması
├── app.dart                # MaterialApp.router, tema, dil
├── firebase_options.dart   # flutterfire configure çıktısı
├── core/
│   ├── constants/          # Koleksiyon adları, sınır değerleri
│   ├── errors/             # AppException ve hata çevirisi
│   ├── router/             # Rotalar, rol koruması
│   ├── state/              # ViewState
│   ├── theme/
│   └── utils/              # Doğrulama, tarih ve para biçimi
├── models/                 # property.dart, appointment.dart ...
├── services/               # auth_service.dart, image_service.dart ...
├── repositories/           # property_repository.dart ...
├── providers/              # session_provider.dart, property_list_provider.dart ...
├── screens/                # Modül başına klasör: auth/, property/, offer/ ...
└── widgets/                # state_view.dart, property_card.dart ...
test/                       # lib/ ile aynı klasör düzeni
rules_test/                 # Security Rules testleri (Node.js)
tool/seed/                  # Başlangıç verisi ve kurulum betiği (Node.js)
tool/mailer/                # Davet e-postası gönderen yerel sunucu (Node.js)
firestore.rules
firestore.indexes.json
```

## 5. Durum yönetimi

- **AR-05** Repository ve service nesneleri uygulamanın kökünde `MultiProvider` ile verilir. Ekrana özel provider'lar ilgili rotada oluşturulur ve ekran kapanınca yok edilir.
- **AR-06** Oturumu `SessionProvider` yönetir. `AuthProvider` adı `firebase_auth` içinde de bulunduğu için kullanılmaz.
- **AR-07** Veri gösteren her provider, durumunu ortak `ViewState` tipiyle sunar:

```dart
sealed class ViewState<T> { const ViewState(); }
class ViewLoading<T> extends ViewState<T> { const ViewLoading(); }
class ViewEmpty<T> extends ViewState<T> { const ViewEmpty(); }
class ViewData<T> extends ViewState<T> { const ViewData(this.value); final T value; }
class ViewError<T> extends ViewState<T> { const ViewError(this.error); final AppException error; }
```

- **AR-08** Ekranlar bu durumu ortak `StateView` bileşeniyle gösterir. `sealed` tip sayesinde unutulan durum derleme hatası verir (NFR-02).
- **AR-09** Kaydetme gibi işlemler sürerken düğme devre dışı kalır; aynı işlem iki kez gönderilmez.
- **AR-10** Form alanlarının geçici değerleri ekranda (`StatefulWidget`) tutulur, provider'a taşınmaz.

## 6. Yönlendirme ve ekran koruması

Oturumun durumları: bilinmiyor (açılış ekranı), okunamadı, çıkış yapılmış, kayıt eksik (hesap var, kullanıcı belgesi yok), giriş yapılmış ve rolü belli. Geçişleri [hesap ve oturum modülünde](modules/01-account-session.md) tanımlıdır.

- **AR-11** Bütün rotalar `core/router/` içinde tanımlanır ve her rotanın izinli rolleri aynı yerde yazılır.
- **AR-12** go_router `redirect` işlevi oturum yoksa girişe, rol uygun değilse kullanıcının kendi ana sayfasına yönlendirir. `SessionProvider` değişince yönlendirme yeniden değerlendirilir.
- **AR-13** Her rolün alt menüsü ayrıdır. Rol, `users/{uid}` belgesinden gerçek zamanlı dinlenir; davet kabul edilince menü yeniden giriş yapmadan değişir.

Rolün Firebase custom claim olarak tutulması Admin SDK ve dolayısıyla sunucu gerektirdiği için rol Firestore'da saklanır. Security Rules rolü aynı belgeden okur.

## 7. Hata yönetimi

- **AR-14** Repository ve service katmanları Firebase hatalarını yakalar ve `AppException` olarak fırlatır. Üst katmanlar Firebase hata tipi görmez.
- **AR-15** Kullanıcıya gösterilen metin `AppException` türünden üretilir. Teknik kod yalnızca hata ayıklama günlüğüne yazılır; günlüğe kişisel veri yazılmaz.

| Kaynak hata | Kullanıcıya gösterilen |
|---|---|
| `permission-denied` | Bu işlem için yetkiniz yok. |
| `unavailable`, `network-request-failed`, `deadline-exceeded`, süre aşımı | İnternet bağlantısı kurulamadı. |
| `not-found` | Kayıt bulunamadı veya silinmiş. |
| `resource-exhausted` | Sistem şu anda yoğun, daha sonra tekrar deneyin. |
| `invalid-credential` | E-posta veya parola hatalı. |
| `email-already-in-use` | Bu e-posta ile kayıtlı bir hesap var. |
| `too-many-requests` | Çok fazla deneme yapıldı, biraz bekleyin. |
| `invalid-email` | Geçerli bir e-posta adresi yazın. |
| `weak-password`, `password-does-not-meet-requirements` | Parola en az 8 karakter olmalı, bir harf ve bir rakam içermeli. |
| `user-disabled` | Bu hesap kapatılmış. |
| İş kuralı ihlali (ör. BR-09) | Kurala özel açıklama |
| Diğer | Beklenmeyen bir hata oluştu. |

`failed-precondition` hatası geliştirme sırasında çoğunlukla eksik dizin anlamına gelir; dizin `firestore.indexes.json` dosyasına eklenir.

## 8. Firestore kullanım kuralları

### Okuma

- **AR-16** Listeler 20 kayıtlık sayfalarla, `orderBy → startAfterDocument → limit` sırasıyla okunur (NFR-04).
- **AR-17** Gerçek zamanlı dinleme yalnızca kullanıcı belgesi, okunmamış bildirimler ve açık olan ayrıntı ekranı için kullanılır. Listeler tek seferlik okunur ve aşağı çekilerek yenilenir. Bu, okuma kotasını korur (NFR-09).
- **AR-18** Raporlardaki sayılar kayıtlar indirilmeden `count()` sorgusuyla alınır.

### Yazma

- **AR-19** Randevu onayı, teklif kabulü, ilan kapatma, ilan devri ve davet kabulü `runTransaction` ile yapılır. Transaction bağlantı yokken başarısız olur; bu NFR-05'in istediği davranıştır.
- **AR-20** İnternet yokken yazma işlemi başlatılmaz. Firestore çevrimdışı yazmayı kuyruğa alır ve `await` bağlantı gelene kadar dönmez; kontrol edilmezse ekran sonsuza kadar yükleniyor görünür.
- **AR-21** Yeni belgenin kimliği yazmadan önce üretilir; tekrar deneme ikinci bir kayıt oluşturmaz.
- **AR-22** Oluşturma ve güncelleme zamanı `FieldValue.serverTimestamp()` ile yazılır, cihaz saatine güvenilmez.
- **AR-23** Randevu saatleri cihazın saat diliminden bağımsız olarak Türkiye saatine (UTC+3) göre seçilir ve gösterilir.
- **AR-24** Enum değerleri Firestore'a İngilizce ve küçük harfle (`published`, `for_sale`) yazılır; Türkçe karşılığı arayüzde verilir.

Mobil transaction sorgu çalıştıramaz, yalnızca kimliği bilinen belgeleri okur. BR-12'de kapatılacak teklif ve randevular önce sorguyla bulunur, ardından transaction içinde tek tek yeniden okunur. Sorgu ile transaction arasında oluşan yeni bir teklifin açık kalma ihtimali vardır; bunun nasıl kapatılacağı 04 numaralı dokümanda çözülür.

### Fotoğraflar

- **AR-25** Fotoğraf, konum bilgisi (EXIF) atılarak JPEG'e çevrilir ve 200 KB'ın altına inene kadar kalite ve boyut düşürülür. İnmiyorsa kullanıcıya hata gösterilir.
- **AR-26** Her fotoğraf ayrı belgede `Blob` olarak tutulur. İlan belgesinde yalnızca en fazla 20 KB'lık kapak küçük resmi bulunur; listeler bununla gösterilir.

## 9. Güvenlik ve yapılandırma

- **AR-27** `firestore.rules` ilgili modülün koduyla birlikte yazılır ve test edilir. Kuralı yazılmamış koleksiyon varsayılan olarak kapalıdır.
- **AR-28** Repoya parola, servis hesabı anahtarı veya imza dosyası konmaz.
- **AR-29** `firebase_options.dart` ve `google-services.json` repoda tutulur. Bu dosyalardaki API anahtarı gizli değildir, zaten APK içinde yer alır ve yalnızca projeyi tanımlar; veriyi koruyan Security Rules'tur. Repoyu klonlayan kişi uygulamayı ek ayar yapmadan çalıştırabilir.

## 10. Ortamlar

| Ortam | Kullanım | Veri |
|---|---|---|
| Firebase Emulator Suite | Geliştirme ve kural testleri | Bilgisayarda, silinebilir; kota harcamaz |
| Firebase projesi | Deneme, demo ve teslim | Gerçek bulut verisi |

Geliştirme sırasında uygulama Chrome'da `flutter run -d chrome --web-port=5500` ile denenir (K22). Teslim edilen platform Android'dir; her modül bitmeden Android'de de denenir, çünkü fotoğraf seçme, geri tuşu ve yerel önbellek web'de farklı davranabilir.

- **AR-30** Emülatör `--dart-define=USE_EMULATOR=true` ile seçilir. Varsayılan, gerçek Firebase projesidir.
- **AR-31** Firestore bölgesi proje kurulurken seçilir ve sonradan değiştirilemez. Türkiye'ye yakınlığı nedeniyle `europe-west3` (Frankfurt) kullanılır.

### Geliştirme makinesi

| Araç | Durum (2026-12-26) |
|---|---|
| Flutter 3.47.5, Android SDK 37, JDK 21 (Flutter ayarında) | Hazır |
| Node.js 22 | Hazır. Kural testleri Node.js 24.12 ister, GitHub Actions'ta 24 kullanılır |
| Firebase CLI 16.0.1 | Hazır. Emülatör için JDK 25 ister; bilgisayarda yok, GitHub Actions'ta 25 kullanılır |
| Firebase CLI oturumu | Açık |
| FlutterFire CLI 1.5.0 | Hazır |
| Android sanal cihaz | Hazır: `portfoycep_api35` (Android 15) |

Android tarafında `minSdk` 24 (Android 7.0) ve uygulama kimliği `com.portfoycep.app` kullanılır. Uygulama kimliği Firebase'e kaydedildikten sonra değiştirilmez.

## 11. Test stratejisi

| Tür | Kapsam | Araç |
|---|---|---|
| Birim | Doğrulama, durum geçişleri, model dönüşümü, provider | `flutter_test`, `mocktail` |
| Repository | Okuma, yazma, sayfalama, transaction | `fake_cloud_firestore` |
| Widget | Yükleniyor, veri, boş ve hata durumları; form doğrulama | `flutter_test` |
| Security Rules | Her rol için izinli ve yasak işlemler | Firestore Emulator, `@firebase/rules-unit-testing` |
| Mimari | AR-01 | `test/architecture_test.dart` |
| Elle | `02` dokümanındaki kabul senaryoları | Chrome; modül bitmeden Android (K22) |

- **AR-32** Yetki testleri `fake_cloud_firestore` ile yapılmaz; gerçek kural motorunu çalıştıran emülatör kullanılır.
- **AR-33** Test adı, doğruladığı gereksinimin numarasını içerir: `BR-09: aynı saate ikinci onay engellenir`.
- **AR-34** `flutter analyze`, `flutter test` ve Security Rules testleri her push'ta GitHub Actions ile de çalıştırılır. Kural testleri orada yerel emülatörü kullanır, gerçek projeye bağlanmaz.

## 12. Kodlama standartları

- **AR-35** Kod, dosya ve değişken adları İngilizce; arayüz metinleri ve dokümanlar Türkçedir. Dosyalar `snake_case`, sınıflar `PascalCase` olur.
- **AR-36** `flutter_lints` kurallarına ek olarak `strict-casts`, `strict-inference`, `unawaited_futures` ve `prefer_single_quotes` açıktır. Uyarı bırakılmaz.
- **AR-37** Model alanları `final` olur, değişiklik `copyWith` ile yapılır.
- **AR-38** Renk, boşluk ve yazı stilleri temadan alınır; ekran içinde sabit renk yazılmaz.
- **AR-39** Yorum yalnızca kodun kendisinden anlaşılmayan bir nedeni açıklar. İş kuralı uygulayan yerde kural numarası yazılır.
- **AR-40** Bir dosya 300 satırı geçerse bölünmesi değerlendirilir.

## 13. Fonksiyonel olmayan gereksinimlerin karşılığı

| Gereksinim | Teknik karşılık |
|---|---|
| NFR-01 Backend yetkisi | AR-27, AR-32 |
| NFR-02 Ekran durumları | AR-07, AR-08 |
| NFR-03 Türkçe hata mesajı | AR-14, AR-15 |
| NFR-04 Sayfalama ve küçük resim | AR-16, AR-26 |
| NFR-05 Çevrimdışı davranış | AR-19, AR-20, Firestore yerel önbelleği |
| NFR-06 Ekran boyutları | Widget testleri 360 dp genişlikte çalışır; ayrıntı `05` dokümanında |
| NFR-07 Açık ve koyu tema | AR-38, tercih `shared_preferences` ile saklanır |
| NFR-08 İşlem onayı | Ortak onay penceresi bileşeni (`widgets/`) |
| NFR-09 Ücretsiz kota | AR-16, AR-17, AR-18, AR-26, AR-30 |

## 14. Bu dokümanda alınan yeni kararlar

K22 dışındakiler 2026-12-22 tarihinde kabul edildi.

| No | Karar | Gerekçe |
|---|---|---|
| K9 | Firebase yapılandırma dosyaları repoda tutulur (AR-29) | Hoca repoyu klonlayıp doğrudan çalıştırabilir |
| K10 | Geliştirme yerel emülatörde, demo tek bir gerçek Firebase projesinde yapılır | Kota harcanmaz, demo verisi bozulmaz |
| K11 | Her push'ta GitHub Actions analiz ve testleri çalıştırır (AR-34) | Bozuk kod hemen görülür |
| K22 | Geliştirme denemeleri Chrome'da yapılır, teslim platformu Android kalır (2026-12-27) | Sanal cihaz bilgisayarda sorun çıkarıyor; Chrome daha hızlı açılır |
