# Modül 01 – Hesap ve Oturum

| | |
|---|---|
| **Durum** | Onaylandı |
| **Prompt** | [P-012](../prompts/012-account-session-doc.md) |
| **Aşama** | 4A ([yol haritası](../00-roadmap.md)) |
| **Dayandığı dokümanlar** | [02](../02-functional-requirements.md) 1. ve 11. bölüm, [03](../03-technical-architecture.md) 5–8. bölüm, [04](../04-database-design.md) `users`, [05](../05-ui-ux-guidelines.md) SCR-01 – 05, 30, 31, [06](../06-authentication-authorization.md) 1. ve 2. bölüm |

Kullanıcı bu modülle hesap açar, giriş yapar, profilini yönetir ve güvenli biçimde çıkar. Sonraki bütün modüller, buradaki oturum ve rol bilgisini kullanır.

## 1. Kapsam

| Bu modülde | Sonra |
|---|---|
| Kayıt, giriş, çıkış, oturumun korunması | Ofis kurma ve davetler: 4B |
| Parola sıfırlama, e-posta doğrulama | `roles` koleksiyonu ve izin listesi: 4B, ilk kez ofis kurarken gerekir |
| Yarım kalmış kaydın tamamlanması | Rollere göre ana sayfa içeriği: ilgili modüller |
| Profil, tema seçimi | Bildirim zili: 9. aşama |
| Role göre ekran koruması | |

Parola ve e-posta değiştirme ile hesap silme `02` dokümanında yoktur, yapılmaz. Parolasını değiştirmek isteyen kullanıcı parola sıfırlamayı kullanır.

Kaydolan kişi hesap türünü seçer (K32), ama rolü müşteri olarak başlar. Diğer roller 4B'de, ofis kurarak veya davet kabul ederek oluşur.

## 2. Gereksinimler

| Gereksinim | Nerede karşılanır |
|---|---|
| FR-AUTH-01 Kayıt | SCR-03 |
| FR-AUTH-02 Giriş | SCR-02 |
| FR-AUTH-03 Çıkış | SCR-31 |
| FR-AUTH-04 Oturumun korunması | SCR-01 |
| FR-AUTH-05 Parola sıfırlama | SCR-04 |
| FR-AUTH-06 E-posta doğrulama | SCR-05, SCR-30 |
| FR-AUTH-07 Role göre yönlendirme | Router; menüler 4B ve sonraki modüllerle dolar |
| FR-AUTH-08 Profil güncelleme | SCR-30 |
| FR-AUTH-09 Bilgilendirme ve onay | SCR-03 (K24) |

## 3. Oturum durumları

```mermaid
stateDiagram-v2
    [*] --> Bilinmiyor: uygulama açılır
    Bilinmiyor --> Oturumsuz: hesap yok
    Bilinmiyor --> GirişYapılmış: hesap ve kullanıcı belgesi var
    Bilinmiyor --> KayıtEksik: hesap var, belge yok
    Bilinmiyor --> Okunamadı: belge okunamadı
    Okunamadı --> Bilinmiyor: tekrar dene
    Okunamadı --> Oturumsuz: çıkış
    Oturumsuz --> GirişYapılmış: giriş veya kayıt
    Oturumsuz --> KayıtEksik: girişte belge yok
    KayıtEksik --> GirişYapılmış: bilgiler tamamlanır
    KayıtEksik --> Oturumsuz: çıkış
    GirişYapılmış --> Oturumsuz: çıkış
```

| Durum | Açılan ekran |
|---|---|
| Bilinmiyor | Açılış |
| Okunamadı | Açılış; hata mesajı, "Tekrar dene" ve "Çıkış yap" |
| Oturumsuz | Giriş; yalnızca kayıt ve parola sıfırlamaya geçilebilir |
| Kayıt eksik | Kayıt ekranının tamamlama hâli |
| Giriş yapılmış | Ana sayfa; giriş ve kayıt ekranlarına geri dönülemez |

- Kullanıcı belgesi gerçek zamanlı dinlenir (AR-13); rol değişince menü yeniden giriş yapmadan değişir.
- **"Belge yok" kararı yalnızca sunucu cevabıyla verilir.** İnternet yokken Firestore, önbellekte bulamadığı belgeyi de "yok" diye bildirebilir. Bu ayrım yapılmazsa kayıtlı kullanıcıdan bilgileri yeniden istenir.
- Kayıt sırasında hesap, belgeden kısa süre önce oluşur. Kayıt işlemi bitene kadar tamamlama ekranı gösterilmez.

## 4. Akışlar

### Kayıt

1. Form doğrulanır, internet yoksa işlem başlatılmaz (AR-20).
2. Authentication hesabı açılır.
3. `users/{uid}` belgesi `customer` rolüyle yazılır.
4. Türkçe doğrulama e-postası gönderilir.
5. Ana sayfa açılır.

| Aksaklık | Davranış |
|---|---|
| E-posta kayıtlı | "Bu e-posta ile kayıtlı bir hesap var." Form silinmez. |
| 3. adım başarısız | Hesap açılmıştır; tamamlama hâli açılır, yalnızca ad, telefon ve onay istenir. Uygulama kapanırsa sonraki girişte aynı ekran gelir. |
| 4. adım başarısız | Kayıt geçerlidir. E-posta ana sayfadaki banttan yeniden istenir. |

### E-posta doğrulama

- Doğrulanmamış müşterinin ana sayfasında ve herkesin profilinde "E-postanızı doğrulayın" bandı görünür: "Yeniden gönder" ve "Doğruladım".
- Yeniden gönderme 60 saniyede bir yapılabilir, kalan süre düğmede yazar.
- "Doğruladım" düğmesinde ve uygulamaya geri dönüldüğünde durum sunucudan yenilenir, ardından oturum bilgisi tazelenir. Tazelenmezse Security Rules eski değeri görür.
- Doğrulama, uygulamanın kullanımını engellemez; 4B'deki davetler için gerekir (BR-03).

### Parola sıfırlama

Adres kayıtlı olsun olmasın aynı mesaj çıkar: "Bu adrese kayıtlı bir hesap varsa bağlantı gönderdik." Firebase "kullanıcı bulunamadı" dönerse bu da başarı gibi gösterilir. Bağlantı hatası ve çok fazla deneme ayrıca bildirilir.

### Çıkış

1. Onay istenir.
2. Kullanıcı belgesinin dinleyicisi kapatılır.
3. Oturum sonlandırılır.
4. Cihazdaki Firestore önbelleği silinir (K20).

Dördüncü adım başarısız olursa çıkış geri alınmaz. Uygulama oturumsuz her açıldığında, Firestore kullanılmadan önce önbellek yeniden silinir. Çıkış internet olmadan da çalışır. Web'de Firestore veriyi diske yazmadığı için bu adım yalnızca Android'de yapılır.

## 5. Ekranlar

| Ekran | İçerik ve davranış |
|---|---|
| SCR-01 Açılış | Oturum belli olana kadar logo; okunamadıysa hata durumu |
| SCR-02 Giriş | E-posta, parola (göster/gizle), "Giriş yap", "Parolamı unuttum", "Hesap oluştur", hesap türlerinin açıklaması |
| SCR-03 Kayıt | Hesap türü (zorunlu, seçili gelmez), ad soyad, e-posta, telefon, parola, bilgilendirme kutusu, "Hesap oluştur" |
| SCR-03 tamamlama hâli | "Kaydınızı tamamlayın" başlığı; hesap türü yine sorulur, e-posta salt okunur, parola sorulmaz; "Çıkış yap" |
| SCR-04 Parola sıfırlama | E-posta, "Bağlantı gönder"; gönderilince mesaj ve "Girişe dön" |
| SCR-05 Ana sayfa | "Merhaba, Ayşe", doğrulama bandı, profile giden resim |
| SCR-30 Profil | Fotoğraf, ad, telefon düzenlenir; e-posta ve rol salt okunur; Ayarlar'a geçiş |
| SCR-31 Ayarlar | Tema (Sistem, Açık, Koyu), "Çıkış yap" |

```
┌──────────────────────────────┐
│ ‹  Hesap oluştur             │
│ Ad soyad                     │
│ [                          ] │
│ E-posta                      │
│ [                          ] │
│ Telefon                      │
│ [ 05                       ] │
│ Parola                       │
│ [                        👁 ] │
│ En az 8 karakter, bir harf   │
│ ve bir rakam                 │
│ [ ] Bilgilendirme metnini    │
│     okudum, onaylıyorum      │
├──────────────────────────────┤
│ [       Hesap oluştur      ] │
│ Hesabınız var mı? Giriş yapın│
└──────────────────────────────┘
```

- İşlem sürerken düğme kapanır ve içinde gösterge döner (AR-09).
- Giriş formunda parola kuralı denetlenmez, yalnızca boş olup olmadığına bakılır.
- Yetkisiz rotada ana sayfa açılır ve "Bu sayfaya erişiminiz yok." yazar.
- Menüde yalnızca bitmiş modüller görünür (K25). Bu modülde tek sekme olduğu için alt menü henüz çıkmaz.
- Bilgilendirme metni ayrı pencerede açılır. Hangi verinin (ad, e-posta, telefon, fotoğraf) neden alındığını, Google Firebase sunucularında saklandığını, kimlere gösterildiğini ve uygulamanın bir ders projesi olduğunu sade dille anlatır.

## 6. Veri

Yalnızca `users/{uid}` kullanılır; alanlar `04` dokümanındadır.

| Alan | Kayıtta yazılan |
|---|---|
| `fullName` | Baştaki ve sondaki boşluklar atılmış ad |
| `email` | Oturumdaki adres, küçük harfle |
| `phone` | 11 hane, boşluksuz |
| `role` | `customer` |
| `officeId`, `invitationId`, `avatar` | Boş |
| `ownerIds` | Boş liste |
| `accountType` | Formda seçilen hesap türü |
| `consentAt`, `createdAt`, `updatedAt` | Sunucu zamanı |

E-posta doğrulama durumu Firestore'a yazılmaz, oturumdan okunur. Tema seçimi cihazda saklanır ve çıkışta silinmez; kişisel veri değildir. Parola hiçbir yere kaydedilmez.

## 7. Yetkilendirme

| İşlem | Security Rules koşulu |
|---|---|
| Okuma | Yalnızca kendi belgesi; liste sorgusu herkese kapalı |
| Oluşturma | Belge kimliği `uid`; alanlar 6. bölümdeki gibi; `role` `customer`; e-posta oturumdakiyle aynı; zamanlar `request.time` |
| Güncelleme | Yalnızca `fullName`, `phone`, `avatar`, `updatedAt` değişebilir (AU-01) |
| Silme | Kapalı |

Ad uzunluğu, telefon biçimi ve 20 KB fotoğraf sınırı kuralda da denetlenir (AU-09). Rol değiştiren geçişler 4B'de, ofis ve davet kurallarıyla birlikte açılır; o zamana kadar rol hiçbir yolla değişmez.

## 8. Diğer modüllerle ilişki

| Modül | İlişki |
|---|---|
| 4B Ofis ve davetler | Rolü değiştirir, doğrulanmış e-postayı kullanır, danışman kartını profil güncellemesine bağlar |
| Hepsi | `SessionProvider` üzerinden `uid`, rol ve ofis bilgisini alır |
| Portföy | Fotoğraf seçme ve küçültme servisini yeniden kullanır |

## 9. Test senaryoları

### Güvenlik kuralları (emülatör)

| No | Geçmeli | Reddedilmeli |
|---|---|---|
| TS-01 | Kendi belgesini müşteri olarak oluşturma | Başka rolle, dolu `officeId` veya `ownerIds` ile oluşturma |
| TS-02 | Oturumdaki e-posta ile oluşturma | Başka e-posta veya başkasının kimliğiyle oluşturma |
| TS-03 | Kendi belgesini okuma | Başkasınınkini, oturumsuz veya liste olarak okuma |
| TS-04 | Ad, telefon ve fotoğraf güncelleme | `role`, `officeId`, `ownerIds`, `email` güncelleme (AC-02) |
| TS-05 | Sınırlar içindeki değerler | Kısa ad, hatalı telefon, 20 KB üstü fotoğraf, cihaz saatiyle yazma |
| TS-06 | – | Belgeyi silme |

### Uygulama

| No | Senaryo | Beklenen |
|---|---|---|
| TS-07 | Yeni kullanıcı kaydolur (AC-01) | Ana sayfa açılır |
| TS-08 | Kullanıcı belgesi yazılamaz | Tamamlama hâli açılır; tamamlanınca ana sayfa |
| TS-09 | Önbellek boşken internetsiz açılış | Tamamlama değil, "Okunamadı" durumu |
| TS-10 | Yanlış parola | "E-posta veya parola hatalı.", form korunur |
| TS-11 | Kayıtlı olmayan adresle parola sıfırlama | Kayıtlı adresle aynı mesaj |
| TS-12 | Oturumsuz `/home`, oturumluyken `/login` | Sırasıyla giriş ve ana sayfa |
| TS-13 | Rolü uygun olmayan rota | Ana sayfa ve uyarı |
| TS-14 | Çıkış, ardından geri tuşu | Korumalı ekran açılmaz |
| TS-15 | Çıkış, ardından aynı açılışta başka hesapla giriş | Hatasız çalışır, ilk hesabın verisi görünmez |
| TS-16 | Düğmeye arka arkaya basma | Tek istek gider |
| TS-17 | 360 dp genişlik, 1,3 kat yazı | Taşma olmaz |

TS-15 hem Chrome'da hem Android'de elle denenir; önbellek ikisinde farklı çalışır.

## 10. Kod adımları

Her adım ayrı onaylanır ve ayrı commit olur.

| Adım | İçerik | Chrome'da görünen |
|---|---|---|
| 1 | Kullanıcı modeli, `users` kuralları ve testleri | – |
| 2 | Authentication servisi, bağlantı servisi, kullanıcı repository'si | – |
| 3 | Oturum yönetimi ve yönlendirme; giriş, kayıt ve parola sıfırlama ekranları | Giriş ve kayıt |
| 4 | Ana sayfa ve e-posta doğrulama | Ana sayfa |
| 5 | Profil, ayarlar, tema ve çıkış | Profil, ayarlar |
| 6 | Profil fotoğrafı | Fotoğraf |
| 7 | Android'de deneme ve kayıt | – |

Üçüncü adımda gerçek hesap açılabilmesi için `users` kurallarının gerçek Firebase projesine gönderilmesi gerekir. Bu, o adımda ayrıca sorulur.

## 11. Bitti sayılması için

- TS-01 – TS-17 geçer; otomatik testler GitHub Actions'ta çalışır.
- Kullanıcı gerçek Firebase projesinde kaydolur, çıkar, yeniden girer ve uygulamayı kapatıp açınca oturumu korunur.
- Modül Chrome'da ve Android'de denenmiştir.

## 12. Kararlar

2026-12-27 tarihinde kabul edildi.

| No | Karar | Gerekçe |
|---|---|---|
| K23 | 4. aşama ikiye bölünür: 4A hesap ve oturum, 4B ofis ve davetler | Giriş ekranı daha erken çalışır, her parça tek başına denenebilir |
| K24 | İsteğe bağlı FR-AUTH-09 (bilgilendirme ve onay) bu modülde yapılır | Kayıt ekranına tek kutu ekler; sonra eklenirse eski kullanıcıların onayı eksik kalır |
| K25 | Menüde yalnızca bitmiş modüller görünür, "yakında" sayfası yapılmaz | Boş ekran bitmiş sayılmaz; kullanıcı çalışmayan yere girmez |
