# PortföyCep: Çalışma Kuralları

Emlak ofisleri için çok rollü Flutter uygulaması. Mobil Yazılım Geliştirme (YZL403) dönem projesi.
Yöntem **Prompt Driven Development (PDD)**: hoca yalnızca uygulamayı değil, geliştirme sürecini de değerlendirir.

Kullanıcıyla Türkçe konuş, kısa ve sade anlat. Yaptığını dosya adlarıyla göster; öğrenci kodu hocaya kendisi anlatacak.

## Önce oku

| Ne zaman | Dosya |
|---|---|
| Her oturumda | `docs/00-roadmap.md` (nerede kaldık), `CONTRIBUTING.md` (dal ve commit kuralları) |
| Prompt yazarken | `docs/prompts/README.md`, `docs/prompts/_template.md`, ilgili `docs/modules/` dosyası |
| Kod yazarken | `docs/03-technical-architecture.md` (AR kuralları) ve onaylı modül promptu |
| Veri veya yetki işinde | `docs/04-database-design.md`, `docs/06-authentication-authorization.md` |
| Ekran yazarken | `docs/05-ui-ux-guidelines.md` |

Bu dosya ile `docs/` çelişirse `docs/` geçerlidir; çelişkiyi kullanıcıya bildir.

## Süreç: tek komutla baştan sona üretim yok

Hoca adım adım ilerleyen bir süreç istiyor. Her seferinde **tek adım** yap, sonucu göster, onay bekle.

1. **Gereksinim:** `docs/modules/<modül>.md`
2. **Prompt:** `docs/prompts/NNN-konu.md`, şablondan. Kod promptunda bütün başlıklar doldurulur.
3. **Onay:** Kullanıcı onaylamadan kod yazılmaz.
4. **Kod:** model → güvenlik kuralı → repository → provider → ekran. Her parça ayrı adımdır.
5. **Test ve kontrol:** testler, `flutter analyze`, telefonda veya sanal cihazda deneme.
6. **Kayıt:** promptun "Sonuç ve inceleme" bölümü, `docs/prompts/README.md` tablosu ve yol haritası güncellenir.

- Kullanıcı "hepsini yap" derse bile işi adımlara böl ve ilk adımı yap.
- Bir modül bitmeden sonrakine geçme. Onaylı promptun kapsamı dışında kod yazma.
- Çıktı beğenilmezse eski promptu silme; düzeltmeyi aynı dosyanın "Düzeltme promptları" tablosuna ekle.
- Projede dosya veya karar değiştiren her kullanıcı isteği prompt kaydına girer.
- "Öğrenci isteği" bölümüne kullanıcının cümlesini olduğu gibi yaz.
- Sonuçları dürüst yaz: çalışmayan, denenmeyen veya elle düzeltilen kısım açıkça belirtilir.
- Mimariyi, veri modelini veya yetkileri etkileyen değişiklikte ilgili doküman aynı committe güncellenir.

## Mimari

Klasörler hocanın örnek yapısıdır, değiştirme:
`core/ models/ services/ repositories/ providers/ screens/ widgets/`

- Akış: ekran → provider → repository veya service → Firebase. Ekran Firebase'e doğrudan erişmez.
- `cloud_firestore` yalnızca `repositories/`, `models/`, `main.dart`; `firebase_auth` yalnızca `services/`, `main.dart` içinde (AR-01). `test/architecture_test.dart` bunu denetler; testi gevşetme.
- Yeni paket gerekiyorsa önce sor; onaylanırsa `03` dokümanındaki tabloya ekle.
- İlaç Takip lab ödevindeki presentation/domain/persistence klasörleri bu projede **kullanılmaz**.

## Hocanın şartları

- En az 15 koleksiyon, iş akışıyla anlamlı ilişki içinde
- En az 15 ekran; her veri ekranında yükleniyor, hata ve boş durumları
- Çevrimiçi backend. Sahte veya sabit veriyle çalışan ekran bitmiş sayılmaz.
- Kayıt, giriş, çıkış ve oturum yönetimi
- Birden fazla rol; role göre menü ve ekran; işlem bazında yetki
- Yetki **Firestore Security Rules** içinde de uygulanır. Düğme gizlemek güvenlik değildir.
- Farklı ekran boyutlarına uyum; Android'de gerçek veya sanal cihazda çalışma
- Dokümanlar uygulamanın gerçek haliyle tutarlı

## Commit

- Ayrıntı `CONTRIBUTING.md` dosyasında: `tür(kapsam): kısa açıklama`, sonunda `Prompt: P-XXX`.
- Bir adım bitip onaylanınca **hemen** commit ve push öner. Adımları biriktirip toplu gönderme.
- Bir commit tek iş yapar; prompt, koddan önce ayrı committe girer.
- Commit ve push'tan önce mesajı ve değişen dosyaları göster, onay al.
- Commit tarihini değiştirme, geçmişi yeniden yazma, force push yapma.
- Kod kendi dalında geliştirilir. Modül bitip testler ve GitHub Actions geçince `main` dalına birleştirmeyi öner; yarım kod `main` dalına girmez.

## Hata olursa

1. Hata mesajını oku, nedenini bir cümleyle açıkla. Nedeni bulmadan kod değiştirme.
2. Yalnızca hataya neden olan yeri düzelt; hatayı ait olduğu katmanda çöz.
3. Testi silerek, atlayarak veya beklenen sonucu değiştirerek geçiştirme. Test yanlışsa nedenini açıkla ve onay al.
4. Güvenlik kuralını hata gitsin diye gevşetme.
5. Düzeltmeden sonra kontrolleri yeniden çalıştır.
6. Aynı hata 2 denemede çözülmezse dur, ne denediğini yaz ve sor.

## Komutlar

```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```

Commit'ten önce biçim, analiz ve test hatasız olmalıdır; GitHub Actions aynısını denetler.

## Önce sorulacaklar

- Firebase projesi oluşturma, bölge seçimi (geri alınamaz) ve gerçek projeye kural gönderme
- Ücretli hizmet gerektiren her şey (yalnızca ücretsiz plan kullanılır, K4)
- Dosya silme, dal birleştirme, paket ekleme

Parola, servis hesabı anahtarı ve imza dosyası repoya girmez, sohbete yazılmaz.
