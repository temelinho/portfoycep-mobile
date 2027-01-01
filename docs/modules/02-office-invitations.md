# Modül 02 – Ofis, Davetler ve Roller

| | |
|---|---|
| **Durum** | Onaylandı |
| **Prompt** | [P-014](../prompts/014-office-invitations-doc.md) |
| **Aşama** | 4B ([yol haritası](../00-roadmap.md)) |
| **Dayandığı dokümanlar** | [02](../02-functional-requirements.md) 1. ve 10. bölüm, [04](../04-database-design.md) `roles`, `offices`, `invitations`, `agents`, `owners`, `locations`, [05](../05-ui-ux-guidelines.md) SCR-05, 24 – 28, [06](../06-authentication-authorization.md) 2 – 8. bölüm |

Bu modülle müşteri ofis kurar, ofis sahibi emlakçı ve mal sahibi davet eder, davet edilen kişi kabul edince rolü değişir. Dört rol ilk kez burada ortaya çıkar; sonraki bütün modüller bu rollere dayanır.

## 1. Kapsam

| Bu modülde | Sonra |
|---|---|
| `roles` ve `locations` başlangıç verisi | `property_features` verisi: portföy |
| Ofis kurma ve bilgilerini düzenleme | Emlakçı ayrıntısında ilanlar ve devir (FR-PRP-09): portföy |
| Davet gönderme, iptal, kabul ve ret | Davet bildirimi (FR-NTF-01): 9. aşama |
| Emlakçı listesi, ayrıntısı, ofisten çıkarma | Mal sahipleri ekranı (SCR-18) ve kayıt düzenleme: portföy |
| Role göre ana sayfa ve alt menü | Ana sayfadaki ilan, randevu ve teklif bölümleri: ilgili modüller |

## 2. Gereksinimler

| Gereksinim | Nerede karşılanır |
|---|---|
| FR-OFF-01 Ofis kurma | SCR-28 `/office/new` |
| FR-OFF-02 Ofis bilgilerini güncelleme | SCR-28 `/office` |
| FR-OFF-03 Davet oluşturma | SCR-24 ve SCR-26'dan açılan davet paneli |
| FR-OFF-04 Daveti yanıtlama | SCR-27 |
| FR-OFF-05 Davet iptali | SCR-26 |
| FR-OFF-06 Emlakçıları görme | SCR-24, SCR-25 |
| FR-OFF-07 Emlakçı çıkarma | SCR-25 |
| FR-AUTH-07 Role göre ana sayfa ve menü | SCR-05, alt menü |

## 3. Davetin durumları

```mermaid
stateDiagram-v2
    [*] --> Beklemede: ofis sahibi gönderir
    Beklemede --> KabulEdildi: davet edilen kişi
    Beklemede --> Reddedildi: davet edilen kişi
    Beklemede --> İptalEdildi: ofis sahibi
```

Yanıtlanan veya iptal edilen davet bir daha değişmez. Aynı kişi yeniden davet edilecekse yeni bir davet oluşur.

## 4. Akışlar

### Ofis kurma

1. Ofis yöneticisi hesabı açan kullanıcı ana sayfadaki "Ofis kur" kartından formu açar. Emlakçı ve müşteri hesabında bu kart yoktur.
2. Ofis adı, telefon, il, ilçe ve adres girilir.
3. `offices` belgesi ve kullanıcının rolü aynı işlemde yazılır (`06`, 2. bölüm).
4. Ofis sahibi ana sayfası ve menüsü, yeniden giriş yapmadan açılır.

Ofis kurmak için e-posta doğrulaması gerekmez; doğrulama yalnızca davetler için zorunludur (BR-03). Ofis kurmadan önce sahipliğin bırakılamayacağı söylenir (K21) ve onay istenir.

### Davet gönderme

| Davet | Formdaki alanlar | Yazılanlar |
|---|---|---|
| Emlakçı | E-posta | `invitations` |
| Mal sahibi | E-posta, ad soyad, telefon | `owners` ve `invitations`, aynı işlemde (K26) |

- Davet oluşunca uygulama, yerel e-posta sunucusundan (`tool/mailer`) kişiye e-posta göndermesini ister (K36). Sonuç mesajda yazar:

  | Durum | Mesaj |
  |---|---|
  | E-posta gitti | "Davet gönderildi, e-posta iletildi." |
  | Davet oluştu, e-posta gitmedi | "Davet oluşturuldu ama e-posta gönderilemedi. Kendisine haber verin." |
  | Sunucu adresi verilmemiş sürüm | "Davet, kişi bu e-postayla kaydolup adresini doğrulayınca uygulamada görünür. Kendisine haber verin." |

- "Yeniden davet et" yeni bir davet oluşturur ve e-postayı yeniden gönderir.
- Aynı adrese bekleyen davet varsa yenisi oluşturulmaz: "Bu adrese bekleyen bir davetiniz var." Ofis sahibi kendi adresini davet edemez.
- Reddedilen veya iptal edilen davette "Yeniden davet et" düğmesi vardır. Mal sahibinde aynı `owners` kaydı kullanılır, ikinci kayıt oluşmaz.

### Daveti yanıtlama

| Kullanıcı | Emlakçı daveti | Mal sahibi daveti |
|---|---|---|
| Emlakçı hesabı | Kabul edebilir | Kabul edemez |
| Müşteri | Kabul edemez | Kabul edebilir |
| Mal sahibi | Kabul edemez | Kabul edebilir, yeni kayıt listesine eklenir (BR-02) |
| Ofis yöneticisi hesabı, ofis kurmadan önce | Kabul edemez | Kabul edemez |

Kabul edilemeyen davette düğme kapalıdır ve nedeni yazar; davet reddedilebilir.

1. E-postası doğrulanmış kullanıcı ana sayfada davet bandını görür (K19).
2. SCR-27'de daveti gönderen ofisin adı ve önerilen rol yazar.
3. Kabul penceresi sonucu söyler: "Yılmaz Emlak ofisinde emlakçı olacaksınız."
4. Davet, kullanıcının rolü ve emlakçı kartı (veya mal sahibi kaydı) aynı transaction'da yazılır (AR-19).
5. Yeni rolün ana sayfası açılır.

Kabul sırasında davet iptal edilmişse "Bu davet artık geçerli değil." yazar ve liste yenilenir.

**Ofisten çıkarılmış emlakçı yeniden davet edilebilir.** Eski kartı `left` durumunda durduğu için yeni kart oluşturulmaz, var olan kart yeni ofisle yeniden etkinleşir (K27).

### Emlakçıyı ofisten çıkarma

1. Ofis sahibi SCR-25'te "Ofisten çıkar" düğmesine basar.
2. Pencere sonucu söyler: "Ayşe Yılmaz ofisinizden çıkarılacak ve ofis kayıtlarına erişimi hemen kesilecek."
3. Kullanıcı belgesi ve emlakçı kartı aynı transaction'da değişir.

Emlakçının açık ilanı varsa düğme kapalıdır ve altında "Önce 3 ilanını başka bir emlakçıya devredin." yazar (BR-04, AC-12). Bu modülde ilan olmadığı için sayaç her zaman sıfırdır; kural yine de yazılır ve test edilir.

### Rol değişince ekran

Rol gerçek zamanlı dinlenir (AR-13). Açık sayfa yeni role kapalıysa ana sayfaya dönülür. Bu geçiş kullanıcının hatası olmadığı için "Bu sayfaya erişiminiz yok." uyarısı **gösterilmez**; uyarı yalnızca rolü değişmemiş kullanıcının yetkisiz sayfa açmasında çıkar.

## 5. Ekranlar

| Ekran | Rol | İçerik ve davranış |
|---|---|---|
| SCR-24 Emlakçılar | OS | Etkin emlakçılar: resim, ad, telefon, açık ilan sayısı; "Emlakçı davet et", gönderilen davetlere geçiş |
| SCR-25 Emlakçı ayrıntısı | OS | Kart bilgileri, kabul edilen davetteki e-posta, ofise katılma tarihi, "Ofisten çıkar" |
| SCR-26 Gönderilen davetler | OS | "Bekleyen" ve "Sonuçlanan" süzgeci; e-posta, rol, tarih, durum etiketi; "İptal et" veya "Yeniden davet et" |
| SCR-27 Gelen davetler | MÜ, MS | Bekleyen davetler; "Kabul et", "Reddet". E-posta doğrulanmamışsa liste yerine doğrulama bandı |
| SCR-28 Ofis bilgileri | MÜ kurar, OS düzenler | Ofis adı, telefon, il, ilçe, adres |

### Ana sayfalar

Yalnızca bitmiş modüllerin bölümleri görünür (K25).

| Rol | Bu modülde görünen |
|---|---|
| MÜ, ofis yöneticisi hesabı | "Ofis kur" kartı |
| MÜ, emlakçı hesabı | Doğrulama bandı, davet bandı, davet yoksa "Ofisinizden davet bekleniyor" kartı; randevu, teklif ve talep bölümü yoktur (K73) |
| MÜ, müşteri hesabı | Doğrulama bandı, davet bandı |
| MS | Davet bandı |
| ED | Ofis adı |
| OS | Ofis adı ve düzenlemeye geçiş, emlakçı sayısı, bekleyen davet sayısı |

Bütün rollerde profil kartı kalır.

### Alt menü

Bu modülde yalnızca ofis sahibinin iki sekmesi olur: Ana sayfa ve Emlakçılar. Diğer rollerde tek sekme bulunduğu için alt menü çıkmaz. 600 dp ve üzerinde alt menünün yerini yan menü alır.

```
┌──────────────────────────────┐
│ Merhaba, Mehmet            ◯ │
├──────────────────────────────┤
│ Yılmaz Emlak               › │
│ Battalgazi, Malatya          │
│ ┌────────────┐┌────────────┐ │
│ │ 4 emlakçı ││ 2 bekleyen │ │
│ │          › ││ davet    › │ │
│ └────────────┘└────────────┘ │
├──────────────────────────────┤
│   Ana sayfa     Emlakçılar  │
└──────────────────────────────┘
```

## 6. Veri

Alanlar `04` dokümanındadır. Bu modül altı koleksiyon ekler veya kullanır: `roles`, `locations`, `offices`, `invitations`, `agents`, `owners`. `users` ile birlikte yedi olur.

| İşlem | Aynı transaction'da yazılanlar |
|---|---|
| Ofis kurma | `offices`, `users` (`role`, `officeId`) |
| Ofis bilgisi değişikliği | `offices`; ad değiştiyse etkin `agents` kartları ve bekleyen `invitations` (`officeName`) |
| Emlakçı daveti | `invitations` |
| Mal sahibi daveti | `owners` (ilk davette), `invitations` |
| Emlakçı daveti kabulü | `invitations`, `users` (`role`, `officeId`, `invitationId`), `agents` |
| Mal sahibi daveti kabulü | `invitations`, `users` (`role`, `ownerIds`, `invitationId`), `owners` (`userId`) |
| Emlakçı çıkarma | `users` (`role`, `officeId`), `agents` (`status`) |
| Emlakçının profil güncellemesi | `users`, `agents` (`fullName`, `phone`, `avatar`) |

### Başlangıç verisi

| Koleksiyon | İçerik | Kimlik |
|---|---|---|
| `roles` | `06`'nın 3. bölümündeki dört rol ve izinleri | Rol adı |
| `locations` | 81 il ve ilçeleri | Plaka kodu (`44`); ilçede `44-battalgazi` biçimi |

Veri `tool/seed/` klasöründeki JSON dosyalarında durur ve kurulum betiğiyle yazılır. Kural testleri aynı `roles` dosyasını okur; böylece test edilen izinle gerçek projedeki izin ayrışamaz. Betik gerçek projede servis hesabı anahtarı ister; anahtar repoya girmez (AR-28).

### Yeni alan sınırları

| Alan | Kural |
|---|---|
| Ofis adı | 3–60 karakter |
| Ofis adresi | 10–200 karakter |

## 7. Yetkilendirme

Yazma işlemlerinde izin (`roles`) ve sahiplik birlikte aranır (AU-04).

| Koleksiyon | İşlem | Koşul |
|---|---|---|
| `roles`, `locations` | Okuma | Oturum açık; yazma kapalı (AU-05) |
| `offices` | Okuma | Kullanıcının kendi ofisi |
| | Oluşturma | `office.create`; `ownerId` kullanıcı; aynı işlemde kullanıcı bu ofisin sahibi oluyor |
| | Güncelleme | `office.update` ve kendi ofisi; `ownerId` değişmez |
| `invitations` | Okuma | Ofis sahibi kendi ofisininkini; davet edilen, doğrulanmış e-postasına geleni |
| | Oluşturma | `invitation.manage`; kendi ofisi ve ofisin gerçek adı; rol `agent` veya `property_owner`; `ownerId` yalnızca mal sahibinde ve ofisin bağlanmamış kaydı |
| | İptal | `invitation.manage`, kendi ofisi, durum bekliyor |
| | Ofis adı güncelleme | `office.update`, kendi ofisi, durum bekliyor; yalnızca `officeName`, ofisin yeni adıyla aynı (K29) |
| | Yanıt | E-posta aynı ve doğrulanmış, durum bekliyor; kabulde kullanıcı belgesi aynı işlemde bu davetle değişiyor |
| `agents` | Okuma | Oturum açık |
| | Oluşturma, yeniden etkinleştirme | Yalnızca davet kabulüyle birlikte; bilgiler kullanıcı belgesiyle aynı, sayaç sıfır |
| | Kendi güncellemesi | Yalnızca ad, telefon ve resim; kullanıcı belgesiyle aynı |
| | Ofis sahibinin güncellemesi | `officeName` (ofisin yeni adıyla aynı) veya `status` (çıkarma) |
| `owners` | Okuma | Ofis sahibi kendi ofisininkini; mal sahibi kendi hesabına bağlı olanı |
| | Oluşturma | `owner.manage`, kendi ofisi, `userId` boş |
| | Hesap bağlama | Yalnızca davet kabulüyle birlikte, `userId` boştan kullanıcıya |

`users` kuralına `06`'nın 2. bölümündeki dört geçiş eklenir: ofis kurma, emlakçı daveti, mal sahibi daveti ve çıkarma. Profil güncellemesi kuralı aynen kalır; kullanıcı emlakçıysa kartının da aynı işlemde güncellenmesi istenir.

`owners` belgelerinin emlakçı tarafından eklenmesi ve düzenlenmesi portföy modülünde açılır.

**Backend'in uygulayamadıkları:** aynı adrese ikinci bekleyen davet (kurallar sorgu çalıştıramaz), ofis adı değişince bütün kartların güncellenmesi ve BR-18. İlk ikisi yalnızca görünümü etkiler, kimseye yetki kazandırmaz.

**BR-18:** Teklif, randevu ve talep modülleri henüz yoktur. Bu modülde denetimin tek bir yeri hazırlanır; her modül kendi açık işlem sorgusunu oraya ekler.

## 8. Diğer modüllerle ilişki

| Modül | İlişki |
|---|---|
| 4A Hesap ve oturum | Rol, ofis ve doğrulama bilgisini oturumdan alır; profil güncellemesi emlakçı kartını da yazar |
| Portföy | `agents` sayacını, `owners` kaydını, `locations` verisini ve izinleri kullanır |
| Teklif, randevu, talep | BR-18 denetimine kendi sorgularını ekler |
| Bildirimler | Davet yanıtlanınca ofis sahibine bildirim ekler |

## 9. Test senaryoları

Numaralar 01. modülden devam eder; aynı numara iki modülde kullanılmaz.

### Güvenlik kuralları (emülatör)

| No | Geçmeli | Reddedilmeli |
|---|---|---|
| TS-18 | `roles` ve `locations` okuma | Oturumsuz okuma, istemciden yazma |
| TS-19 | Ofis yöneticisi hesabının ofis kurması | Yalnızca rolünü değiştirme, yalnızca ofis yazma, var olan ofise sahip olma, başkası adına kurma, emlakçının veya ofis sahibinin kurması |
| TS-20 | Ofis sahibinin kendi ofisini, adla birlikte kart ve bekleyen davetleri güncellemesi | Başka ofis, karta veya davete ofisinkinden farklı ad yazma, emlakçının güncellemesi, `ownerId` değişikliği, sınır dışı alan |
| TS-21 | Emlakçı ve mal sahibi daveti oluşturma | Emlakçının veya müşterinin davet göndermesi, başka ofis adına, `office_owner` rolüyle, başka ofisin kaydıyla, sahte ofis adıyla |
| TS-22 | Davet edilenin kendi davetini okuması | Doğrulanmamış e-posta, başkasının daveti, süzgeçsiz liste |
| TS-23 | Emlakçı davetinin kabulü (AC-03) | Doğrulanmamış veya farklı e-posta, iptal edilmiş veya kullanılmış davet, başka rol veya ofis, kart yazmadan, daveti kapatmadan, mal sahibinin kabulü |
| TS-24 | Mal sahibi davetinin kabulü; ikinci ofis | Eski `ownerIds` kaydını silme, davette olmayan kayıt ekleme, bağlanmış kaydı alma |
| TS-25 | Davet edilenin reddi, ofis sahibinin iptali | Ofis sahibinin kabul etmesi, davet edilenin iptali, yanıtlanmış daveti değiştirme |
| TS-26 | Emlakçı çıkarma | Başka ofisin sahibi, açık ilanı olan emlakçı, kartı değiştirmeden, emlakçının kendini veya başkasını çıkarması |
| TS-27 | Çıkarılan emlakçının yeni davetle dönmesi | Çıkarılan emlakçının eski ofisi okuması (AU-02) |
| TS-28 | Emlakçının profilini kartıyla birlikte güncellemesi | Yalnızca kartı veya yalnızca profili değiştirme, kendi sayacını veya durumunu değiştirme |
| TS-91 | Müşteri hesabının ve türü yazılmamış eski hesabın favori, randevu, teklif ve talep oluşturması; emlakçı hesabının eski teklifini geri çekmesi | Ofise katılmamış emlakçı ve yönetici hesabının aynı kayıtları oluşturması (BR-20) |

### Uygulama

| No | Senaryo | Beklenen |
|---|---|---|
| TS-29 | Ofis yöneticisi hesabı ofis kurar | Ofis sahibi ana sayfası ve menüsü açılır, erişim uyarısı çıkmaz |
| TS-30 | Hatalı e-posta, kendi adresi, bekleyen davet | Davet gönderilmez, neden yazar |
| TS-31 | Doğrulanmamış müşteri | Davet yerine doğrulama bandı görünür |
| TS-32 | Davet kabulü (AC-03) | Yeni rolün ana sayfası yeniden giriş yapmadan açılır |
| TS-33 | Kabul anında iptal edilmiş davet | "Bu davet artık geçerli değil.", liste yenilenir |
| TS-34 | Açık ilanı olan emlakçı (AC-12) | "Ofisten çıkar" kapalı, nedeni yazar |
| TS-35 | Beş yeni rota, dört rol | Yalnızca 5. bölümdeki roller açabilir |
| TS-36 | Listeler: yükleniyor, boş, hata, çevrimdışı | `05`'in 6. bölümündeki metinler, düğmeler kapalı |
| TS-37 | 360 dp genişlik, 1,3 kat yazı | Taşma olmaz |
| TS-44 | Davet e-postası: gitti, gitmedi, sunucu adresi yok | Üç durumda da davet oluşur, doğru mesaj çıkar |
| TS-45 | E-posta sunucusu: yetkisiz, yabancı site, yanıtlanmış davet, ikinci istek, `example.com` | E-posta gönderilmez |
| TS-92 | Ofise katılmamış emlakçının izinleri ve adresleri | Müşteri izinleri yok; favori, randevu formu ve talep adresleri ana sayfaya döner |
| TS-93 | Ofise katılmamış emlakçının menüsü, ana sayfası, ilan ayrıntısı | Ana sayfa, Ara, Profil; randevu, teklif ve favori düğmesi yok |
| TS-38 | Başlangıç verisi | Dört rol `06` ile aynı, 81 il, tekrar eden kimlik yok |
| TS-94 | Demo ilanlarının fotoğrafları | Her fotoğraf var, JPEG; en fazla 200 KB, küçük resim en fazla 20 KB |

## 10. Kod adımları

Her adım çalışan bir parça bırakır; ayrı test edilir ve ayrı commit olur.

| Adım | İçerik | Chrome'da görünen |
|---|---|---|
| 1 | Başlangıç verisi, kurulum betiği, `roles` ve `locations` kuralları, izinlerin uygulamada okunması | – |
| 2 | Ofis kurma ve düzenleme, ofis sahibi ana sayfası | Ofis formu |
| 3 | Davet gönderme, listeleme, iptal | Gönderilen davetler |
| 4 | Gelen davetler, kabul ve ret, emlakçı kartı, role göre ana sayfalar | Gelen davetler |
| 5 | Emlakçı listesi, ayrıntısı, çıkarma, alt menü | Emlakçılar |
| 6 | Chrome'da ve Android'de uçtan uca deneme, kayıtların tamamlanması | – |

Gerçek Firebase projesine kural, dizin veya başlangıç verisi gönderen her iş ayrıca sorulur.

## 11. Bitti sayılması için

- TS-18 – TS-38 geçer, GitHub Actions'ın iki işi de yeşildir.
- Gerçek projede üç ayrı hesapla ofis kurma, emlakçı daveti, mal sahibi daveti ve çıkarma denenmiştir.
- 4A modülünün açık kalan denemeleri (doğrulama e-postası, Android) tamamlanmıştır; doğrulanmış e-posta olmadan davet kabulü gerçek projede denenemez.

## 12. Kararlar

2026-12-31 tarihinde kabul edildi.

| No | Karar | Gerekçe |
|---|---|---|
| K26 | Mal sahibi daveti, `owners` kaydını da aynı işlemde oluşturur | Davet bir `owners` kaydına bağlanmak zorundadır; kayıt ekranı ise ancak portföy modülünde gelir |
| K27 | Ofisten çıkarılan emlakçı yeniden davet edilirse eski kartı yeniden etkinleşir | Kart kimliği `uid` olduğu için ikinci kart oluşturulamaz; `06` yalnızca oluşturmaya izin veriyordu |
| K28 | Ofis adı 3–60, ofis adresi 10–200 karakterdir | `02`'nin 11. bölümünde bu alanların sınırı yoktu; sınırsız alan kuralda denetlenemez |
| K29 | Ofis adı değişince bekleyen davetlerdeki ad da güncellenir | Kabulde kart adı davetten yazılır; eski ad kalırsa kart yanlış ofis adı gösterir |
| K30 | Uygulama davet e-postası göndermez, ofis sahibinden haber vermesi istenir. **K36 ile değişti (2027-01-01)** | Sunucu kodu yoktur (K4); söylenmezse davet edilen kişi e-posta bekler |
| K31 | Başlangıç verisi `firebase-admin` paketini kullanan ayrı bir betikle yazılır | Hazır veriyi istemci yazamaz (AU-05); paket uygulamaya girmez, yalnızca `tool/seed/` içindedir ve ücretsizdir |
| K32 | Kayıtta üç hesap türü vardır: ofis yöneticisi, emlakçı, müşteri veya mal sahibi | Kişi hangi yoldan ilerleyeceğini baştan görür; hesap yalnızca o yolda ilerler |
| K33 | Hesap türü yetki vermez; emlakçı yine ofisten davet alır | Yoksa herkes kendini bir ofisin emlakçısı yapabilirdi |
| K34 | Hesap türü sonradan değişmez; yanlış seçen kişi başka e-postayla kaydolur | Kuralı basit tutar; değiştirme ekranı gerekmez |
| K35 | `accountType` alanı olmayan eski hesapta tür, rolden anlaşılır | Var olan belgeleri değiştirmek gerekmez |
| K36 | Davet e-postasını yerelde çalışan `tool/mailer` sunucusu Gmail ile gönderir; K30'un yerini alır | Kişi davetten kendiliğinden haberdar olur; Gmail ücretsizdir, K4 bozulmaz |
| K37 | E-posta sunucusu yardımcıdır: kapalıyken davet yine oluşur | Davetin geçerliliği Firestore kurallarına bağlı kalır |
| K73 | Favori, randevu, teklif ve talep yalnızca müşteri hesabıyla oluşturulur (2027-01-01) | Her hesap müşteri rolüyle başladığı için ofise katılmamış emlakçı müşteri gibi teklif verebiliyordu |
