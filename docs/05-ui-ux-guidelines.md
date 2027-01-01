# 05 – UI/UX

| | |
|---|---|
| **Durum** | Onaylandı |
| **Prompt** | [P-008](prompts/008-ui-ux-guidelines.md) |
| **Dayandığı dokümanlar** | [02 – Fonksiyonel Gereksinimler](02-functional-requirements.md), [03 – Teknik Mimari](03-technical-architecture.md), [04 – Veritabanı Tasarımı](04-database-design.md) |

Uygulamada 31 ekran vardır. Alt panel ve pencereler bu sayıya dahil değildir.

**Roller:** OS = ofis sahibi, ED = emlakçı, MS = mal sahibi, MÜ = müşteri

## 1. Tasarım ilkeleri

- **Önce sıradaki iş.** Her rolün ana sayfası, o kişinin bekleyen işlerini en üstte gösterir.
- **Yapılamayan işlem gösterilmez.** Düğmeler role ve kaydın durumuna göre çıkar. Geçici bir engel varsa düğme devre dışı kalır ve nedeni altında yazar.
- **Durum her yerde aynı görünür.** Aynı durum, bütün ekranlarda aynı renk, simge ve metinle gösterilir.
- **Tek elle kullanım.** Ana işlem düğmesi ekranın altındadır.

## 2. Ekranlar

| No | Ekran | Rota | Rol | Gereksinimler |
|---|---|---|---|---|
| SCR-01 | Açılış | `/splash` | Herkes | FR-AUTH-04 |
| SCR-02 | Giriş | `/login` | Oturumsuz | FR-AUTH-02 |
| SCR-03 | Kayıt | `/register` | Oturumsuz; kaydı yarım kalan kullanıcı | FR-AUTH-01, FR-AUTH-09 |
| SCR-04 | Parola sıfırlama | `/forgot-password` | Oturumsuz | FR-AUTH-05 |
| SCR-05 | Ana sayfa | `/home` | Herkes | FR-AUTH-07, FR-NTF-03 |
| SCR-06 | İlan arama | `/search` | Herkes | FR-SRC-01 – FR-SRC-06 |
| SCR-07 | İlan ayrıntısı | `/properties/:id` | Herkes | FR-SRC-01, FR-SRC-07, FR-PRP-05, FR-PRP-06, FR-PRP-09 – FR-PRP-11, FR-OFR-01 |
| SCR-08 | İlan formu | `/properties/new`, `/properties/:id/edit` | ED; düzenlemede OS | FR-PRP-01 – FR-PRP-04, FR-PRP-07 |
| SCR-09 | Portföy / Mülklerim | `/portfolio` | OS, ED, MS | FR-PRP-04, FR-PRP-08 |
| SCR-10 | Favoriler | `/favorites` | MÜ | FR-SRC-07 |
| SCR-11 | Randevular | `/appointments` | Herkes | FR-APT-05 – FR-APT-07 |
| SCR-12 | Randevu ayrıntısı | `/appointments/:id` | Herkes | FR-APT-02 – FR-APT-04, FR-APT-07, FR-CRM-02 |
| SCR-13 | Randevu oluşturma | `/properties/:id/appointment` | MÜ, ED | FR-APT-01, FR-APT-08 |
| SCR-14 | Teklifler | `/offers` | Herkes | FR-OFR-05 – FR-OFR-07 |
| SCR-15 | Teklif ayrıntısı | `/offers/:id` | Herkes | FR-OFR-02 – FR-OFR-06, FR-CRM-02 |
| SCR-16 | Müşteriler | `/customers` | OS, ED | FR-CRM-01 |
| SCR-17 | Müşteri ayrıntısı | `/customers/:id` | OS, ED | FR-CRM-01, FR-CRM-03 |
| SCR-18 | Mal sahipleri | `/owners` | OS, ED | FR-PRP-07 |
| SCR-19 | Taleplerim | `/requests` | MÜ | FR-REQ-02 |
| SCR-20 | Talep formu | `/requests/new`, `/requests/:id/edit` | MÜ | FR-REQ-01, FR-REQ-02 |
| SCR-21 | Talebe uyan ilanlar | `/requests/:id/matches` | MÜ | FR-REQ-03 |
| SCR-22 | İlana uyan talepler | `/properties/:id/requests` | ED | FR-REQ-04 |
| SCR-23 | Bildirimler | `/notifications` | Herkes | FR-NTF-01, FR-NTF-02, FR-NTF-04, FR-NTF-05 |
| SCR-24 | Emlakçılar | `/agents` | OS | FR-OFF-06 |
| SCR-25 | Emlakçı ayrıntısı | `/agents/:id` | OS | FR-OFF-06, FR-OFF-07, FR-PRP-09 |
| SCR-26 | Davetler (Emlakçılar sayfasının ikinci sekmesi) | `/invitations` | OS | FR-OFF-03, FR-OFF-05 |
| SCR-27 | Gelen davetler | `/my-invitations` | MÜ, MS | FR-OFF-04, FR-AUTH-06 |
| SCR-28 | Ofis bilgileri | `/office/new`, `/office` | MÜ (kurma), OS (düzenleme) | FR-OFF-01, FR-OFF-02 |
| SCR-29 | Raporlar | `/reports` | OS, ED | FR-RPT-01 – FR-RPT-05 |
| SCR-30 | Profil | `/profile` | Herkes | FR-AUTH-06, FR-AUTH-08 |
| SCR-31 | Ayarlar | `/settings` | Herkes | FR-AUTH-03, NFR-07 |

### Alt panel ve pencereler

| Bileşen | Açıldığı ekran |
|---|---|
| Filtre paneli | SCR-06 |
| Teklif verme, karşı teklif, yeni tutar paneli | SCR-07, SCR-15 |
| Gerekçe penceresi (ret, iptal, yeniden yayına alma) | SCR-07, SCR-12, SCR-15 |
| Emlakçı seçme paneli (devir) | SCR-07, SCR-25 |
| Müşteri, müşteri notu ve mal sahibi formu | SCR-08, SCR-16, SCR-17, SCR-18 |
| Davet oluşturma paneli | SCR-18, SCR-24, SCR-26 |
| Fotoğraf görüntüleyici | SCR-07 |

## 3. Navigasyon

### Alt menü

| Rol | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| MÜ | Ana sayfa | Ara | Favoriler | Randevu | Profil |
| MÜ, ofise katılmamış emlakçı veya ofisini kurmamış yönetici (BR-20) | Ana sayfa | Ara | Profil | – | – |
| ED | Ana sayfa | Portföy | Randevu | Teklifler | Profil |
| OS | Ana sayfa | Portföy | Emlakçılar | Profil | – |
| MS | Ana sayfa | Mülklerim | Randevu | Teklifler | Profil |

Menüde olmayan bölümler (MÜ: Teklifler; ED: Müşteriler; OS: Müşteriler ve Raporlar) ana sayfadan açılır (K42). Üst çubukta her rolde bildirim zili (okunmamış sayısıyla) bulunur. MÜ dışındaki rollerde arama simgesi de vardır; ilan arama bütün rollere açıktır (FR-SRC-01).

### Ekran akışı

```mermaid
flowchart LR
    splash[Açılış] -->|oturum yok| login[Giriş]
    splash -->|oturum var| home[Ana sayfa]
    login --> register[Kayıt]
    login --> forgot[Parola sıfırlama]
    login --> home
    register --> home
    home --> search[İlan arama]
    home --> portfolio[Portföy / Mülklerim]
    home --> appts[Randevular]
    home --> offers[Teklifler]
    home --> notif[Bildirimler]
    home --> profile[Profil]
    search --> detail[İlan ayrıntısı]
    portfolio --> detail
    portfolio --> form[İlan formu]
    detail --> form
    detail --> apptNew[Randevu oluşturma]
    detail --> matchReq[İlana uyan talepler]
    apptNew --> apptDetail[Randevu ayrıntısı]
    appts --> apptDetail
    detail -->|teklif paneli| offerDetail[Teklif ayrıntısı]
    offers --> offerDetail
    profile --> settings[Ayarlar]
    profile --> myInv[Gelen davetler]
    profile --> office[Ofis bilgileri]
```

- Geri tuşu bir önceki ekrana döner. Alt menünün kökündeyken önce Ana sayfaya, oradan uygulama dışına çıkar.
- Bildirime dokununca ilgili ayrıntı ekranı açılır, geri tuşu Bildirimler ekranına döner.
- Yetkisiz bir rota açılırsa kullanıcı ana sayfaya yönlendirilir ve "Bu sayfaya erişiminiz yok." mesajı gösterilir.

## 4. Ana sayfalar

| Rol | İçerik, yukarıdan aşağıya |
|---|---|
| MÜ | E-posta doğrulanmamışsa doğrulama bandı, bekleyen davet varsa davet bandı · sırası müşteride olan teklifler · yaklaşan randevu · etkin talepler ve uyan ilanlara kısayol · yeni ilanlar |
| ED | Onay bekleyen randevular · yanıt bekleyen teklifler · bugünün randevuları · ilan sayıları · "İlan ekle" düğmesi |
| OS | İlan sayıları (duruma göre) · bugünkü randevu ve açık teklif sayısı · Randevular ve Teklifler kısayolu · emlakçı özeti · bekleyen davetler |
| MS | Bekleyen davet varsa davet bandı · mülkleri ve durumları · açık teklifler · yaklaşan randevular |

Yeni kaydolan müşterinin ana sayfasında liste yerine üç başlangıç adımı görünür: ilan ara, talep oluştur, ofis kur.

## 5. Önemli ekranlar

### SCR-05 Ana sayfa (emlakçı)

```
┌──────────────────────────────┐
│ Merhaba, Ayşe      🔍  🔔3  ◯ │
├──────────────────────────────┤
│ Sizi bekleyenler             │
│ ┌──────────────────────────┐ │
│ │ 2 randevu onay bekliyor ›│ │
│ │ 1 teklif yanıt bekliyor ›│ │
│ └──────────────────────────┘ │
│ Bugün                        │
│  14.00  3+1 Daire, Battalgazi│
│  16.00  Villa, Yeşilyurt     │
│ Portföyüm                    │
│ [Yayında 8][Taslak 2][Pasif 1]│
│                 [+ İlan ekle]│
├──────────────────────────────┤
│ Ana  Portföy Rand. Tekl. Müşt│
└──────────────────────────────┘
```

### SCR-07 İlan ayrıntısı (müşteri)

```
┌──────────────────────────────┐
│ ‹                          ♡ │
│        [ fotoğraf 1/8 ]      │
│ 4.250.000 TL      ● Yayında  │
│ Merkezde 3+1 geniş daire     │
│ Battalgazi, Malatya          │
│ 145 m² · 3+1 · Satılık       │
│ İlan no 48213907             │
│ Açıklama ...                 │
│ [Asansör] [Balkon] [Otopark] │
│ Emlakçı: Ayşe Yılmaz        │
│ 0532 123 45 67      Kopyala  │
├──────────────────────────────┤
│ [Randevu iste] [Teklif ver]  │
└──────────────────────────────┘
```

Alttaki işlemler role ve ilanın durumuna göre değişir:

| Durum | MÜ | İlanın ED'si ve ofisin OS'si |
|---|---|---|
| Taslak | Göremez | Düzenle, Yayına al, Sil |
| Yayında | Randevu iste, Teklif ver, Favori | Düzenle, Pasife al, Satıldı/Kiralandı yap |
| Pasif | Göremez | Düzenle, Yayına al |
| Satıldı, Kiralandı | Göremez | Yeniden yayına al (gerekçeyle) |

- Müşterinin bu ilanda açık teklifi varsa "Teklif ver" yerine "Teklifimi gör" çıkar (BR-10).
- "Uyan talepler" yalnızca ilanın emlakçısına, "Emlakçıya devret" yalnızca ofis sahibine görünür.
- Açık adres ve mal sahibi bölümü yalnızca ilanın emlakçısına ve ofis sahibine gösterilir.
- Mal sahibi kendi mülkünü bütün durumlarda görür, işlem yapamaz.
- Başka bir emlakçının veya ofisin yayındaki ilanı yalnızca görüntülenir, işlem düğmesi çıkmaz.

### SCR-08 İlan formu

| Adım | Alanlar |
|---|---|
| 1. Temel bilgiler | İşlem türü, mülk türü, başlık, fiyat, il, ilçe, mal sahibi |
| 2. Ayrıntılar | Alan, oda sayısı, açıklama, özellikler, açık adres |
| 3. Fotoğraflar | Ekleme, silme, sıralama, kapak seçme |

- İkinci adımın sonunda ilan taslak olarak kaydedilir. Ondan önce çıkılırsa "Girdiğiniz bilgiler kaydedilmedi" uyarısı verilir.
- Arsada oda sayısı sorulmaz.
- Üçüncü adımda "Taslak bırak" ve "Yayına al" düğmeleri vardır. Eksik varsa "Yayına al" devre dışı kalır ve eksikler listelenir (BR-05).
- Fotoğraf yüklenirken her birinin durumu ayrı gösterilir; başarısız olan tek başına yeniden denenir.

### SCR-12 Randevu ayrıntısı

| Durum | MÜ | ED |
|---|---|---|
| Beklemede | İptal et | Onayla, Reddet |
| Onaylandı, saati gelmedi | İptal et | İptal et |
| Onaylandı, saati geçti | – | Tamamlandı yap |
| Diğer | – | – |

Ofis sahibi ve mal sahibi yalnızca görüntüler. Müşterinin adı ve telefonu mal sahibine gösterilmez.

### SCR-13 Randevu oluşturma

30 günlük yatay gün seçici ve altında 09.00–18.00 arası saat düğmeleri bulunur. Emlakçının dolu saatleri ve 2 saatten yakın saatler devre dışıdır (BR-07 – BR-09). Seçim yapılınca altta özet ve "Randevu iste" düğmesi çıkar.

### SCR-15 Teklif ayrıntısı

```
┌──────────────────────────────┐
│ ‹  Teklif                    │
│ Merkezde 3+1 geniş daire   › │
│ İlan fiyatı   4.250.000 TL   │
│ Son tutar     4.050.000 TL   │
│ ● Karşı teklif · Sıra sizde  │
├──────────────────────────────┤
│ Geçmiş                       │
│ ○ Müşteri teklif verdi       │
│   3.900.000 TL · 20 Ara 14.10│
│ ○ Emlakçı karşı teklif verdi│
│   4.050.000 TL · 20 Ara 16.32│
├──────────────────────────────┤
│ [Yeni tutar öner]  [Onayla]  │
└──────────────────────────────┘
```

| Durum | MÜ | ED |
|---|---|---|
| Beklemede | Geri çek | Kabul et, Karşı teklif, Reddet |
| Karşı teklif | Onayla, Yeni tutar öner, Geri çek | Reddet |
| Reddedildi, Geri çekildi, Kabul edildi | – (ilan yayındaysa SCR-07'de Teklif ver, K59) | – |

- "Teklifi geri çek" ve "Teklifi reddet" üst çubuktaki menüdedir; altta en fazla iki düğme kalır.
- Müşteri karşı teklifi onayladığında "Emlakçının son onayı bekleniyor" yazar. Böylece kesin kabul sanılmaz.
- İlan pasifse "Kabul et" devre dışıdır ve "İlan yayında değil" yazar (BR-14).
- Kabul penceresi sonuçları açıkça söyler: "İlan satıldı olacak, diğer 3 teklif reddedilecek ve 2 randevu iptal edilecek."
- Ofis sahibi ve mal sahibi yalnızca görüntüler.
- İlan kapanınca müşteri ilan ayrıntısını açamaz. Teklif ve randevu ekranları ilan başlığını kendi kaydından gösterir, ilana giden bağlantı devre dışı kalır ve "İlan yayında değil" yazar.

### SCR-29 Raporlar

Üstte dönem seçimi (Bu ay, Son 3 ay, Bu yıl), altında dört sayı kartı, ilanların duruma göre grafiği ve emlakçı karşılaştırma tablosu bulunur. Emlakçı yalnızca kendi sayılarını görür, karşılaştırma tablosu görünmez. Grafikteki her değer sayıyla da yazılır.

## 6. Yükleniyor, boş ve hata durumları

- **Yükleniyor:** Listelerde kart biçiminde gri iskelet, ayrıntıda ortada gösterge. Düğmeye basılınca gösterge düğmenin içinde döner.
- **Hata:** Simge, `03` dokümanındaki Türkçe mesaj ve "Tekrar dene" düğmesi. Yenileme başarısız olursa ekrandaki veri korunur, hata altta kısa mesajla gösterilir.
- **Çevrimdışı:** Üstte "İnternet bağlantısı yok. Son yüklenen bilgiler gösteriliyor." bandı çıkar, veri değiştiren düğmeler devre dışı kalır.

| Ekran | Boş durum metni | Düğme |
|---|---|---|
| İlan arama | Bu filtrelere uyan ilan yok. | Filtreleri temizle |
| Portföy | Henüz ilanınız yok. | İlan ekle (yalnızca ED) |
| Mülklerim | Size bağlı bir mülk yok. | – |
| Favoriler | Beğendiğiniz ilanlar burada görünür. | İlanlara bak |
| Randevular | Yaklaşan randevunuz yok. | İlanlara bak (yalnızca MÜ) |
| Teklifler | Henüz teklif yok. | İlanlara bak (yalnızca MÜ) |
| Müşteriler | Henüz müşteri kaydı yok. | Müşteri ekle (yalnızca ED) |
| Mal sahipleri | Henüz mal sahibi kaydı yok. | Mal sahibi ekle |
| Taleplerim | Aradığınız mülkü tarif edin, uygun ilan çıkınca haber verelim. | Talep oluştur |
| Talebe uyan ilanlar | Şu anda uyan ilan yok. Yeni ilan çıkınca bildirim alırsınız. | Talebi düzenle |
| İlana uyan talepler | Bu ilana uyan etkin talep yok. | – |
| Bildirimler | Yeni bildiriminiz yok. | – |
| Emlakçılar | Ofisinizde henüz emlakçı yok. | Emlakçı davet et |
| Gönderilen davetler | Bekleyen davet yok. | Davet oluştur |
| Gelen davetler | Size gelen davet yok. | – |
| Raporlar | Bu dönemde kayıt yok. | – |

## 7. Görsel dil

Seçilen tasarım `docs/design/design-selected.html` dosyasındadır (P-018). Material 3 bileşenleri bu dille biçimlenir. Yazı tipi platformun varsayılanıdır (Roboto). Uygulama ilk açılışta açık temayla gelir (K39).

### Renkler

| Kullanım | Açık tema | Koyu tema |
|---|---|---|
| Ana renk / üstündeki metin | `#7040CC` / `#FFFFFF` | `#D6BDFF` / `#2A1259` |
| Vurgulu yüzey / metni | `#F1ECFB` / `#5B2EB1` | `#2E2760` / `#D6BDFF` |
| Zemin | `#FFFFFF` | `#0A0E27` |
| Kart yüzeyi | `#FFFFFF` | `#151A38` |
| Sayı kutusu | `#F7F4FC` | `#151A38` |
| İnce çizgi | `#E6E0EE` | `#2C3360` |
| Metin | `#1D1D1F` | `#F8F7FF` |
| İkincil metin | `#65656B` | `#C6CBE2` |
| Tehlikeli işlem düğmesi / metni | `#B3261E` / `#FFFFFF` | `#F2B8B5` / `#601410` |

### Durum etiketleri

| Anlam | Kullanıldığı durumlar | Simge | Açık (zemin / metin) | Koyu (zemin / metin) |
|---|---|---|---|---|
| Olumlu | Yayında, Onaylandı, Kabul edildi, Etkin | `check_circle` | `#DDF3E4` / `#1B5E35` | `#17402A` / `#A8E5BD` |
| Bekleyen | Beklemede, Karşı teklif | `schedule` | `#FFEFCC` / `#7A4B00` | `#4A3200` / `#FFD98A` |
| Sonuçlanan | Satıldı, Kiralandı, Tamamlandı | `flag` | `#DCEBFA` / `#1B4F82` | `#153A5E` / `#B5D7F7` |
| Olumsuz | Reddedildi, İptal edildi | `cancel` | `#FBE1DF` / `#9B1C1C` | `#5C1A18` / `#FFC9C4` |
| Nötr | Taslak, Pasif, Duraklatıldı, Kapatıldı, Geri çekildi | `remove_circle` | `#E6EBEC` / `#43525A` | `#2D383C` / `#C3CFD3` |

Tablodaki bütün metin ve zemin çiftleri en az 4,5:1 kontrast sağlar; `test/core/theme_test.dart` bunu hesaplar. Etiket her zaman simge ve metin içerir, durum yalnızca renkle anlatılmaz.

### Ölçüler

| Öğe | Değer |
|---|---|
| Boşluk birimi | 4 dp; sık kullanılan 8, 12, 16, 24 |
| Ekran kenar boşluğu | 16 dp |
| Köşe yuvarlaklığı | Kart 18 dp, düğme ve alan 14 dp, alt panel ve pencere 28 dp |
| En küçük dokunma alanı | 48 × 48 dp |
| Ana düğme yüksekliği | 50 dp |
| Yazı | Karşılama 32, fiyat ve sayı 26, sayfa başlığı 24, bölüm başlığı 16, gövde 14, yardımcı metin 12; başlıklar kalın |

### Ortak bileşenler

| Bileşen | Kullanım |
|---|---|
| `BrandMark`, `BrandLogo` | Logo; cep telefonunun üstünde çatı |
| `UserAvatar` | Fotoğraf veya baş harfler; her kişinin rengi adından seçilir ve değişmez |
| `StateView` | Yükleniyor, boş, hata ve veri durumları (AR-08) |
| `StatusChip` | Bütün durum etiketleri |
| `PropertyCard` | Arama, portföy, favori ve eşleşme listeleri |
| `PagedListView` | Kaydırdıkça yüklenen liste ve aşağı çekerek yenileme |
| `PrimaryActionBar` | Ekranın altındaki işlem düğmeleri |
| `ConfirmDialog`, `ReasonDialog` | Onay ve gerekçe pencereleri |
| `OfflineBanner` | Bağlantı uyarısı |
| `MoneyField`, `PhoneField` | Biçimli para ve telefon girişi |

## 8. Ekran boyutları

| Genişlik | Davranış |
|---|---|
| 360–599 dp | Tek sütun, alt menü |
| 600 dp ve üzeri | Alt menü yerine yan menü, form ve ayrıntılar en fazla 600 dp genişlikte ortalı |

- Yazı boyutu sistem ayarına uyar. Ekranlar 1,3 kat yazı büyüklüğünde taşmadan çalışır.
- Klavye açıldığında etkin alan ve kaydet düğmesi görünür kalır.
- Yatay kullanım desteklenir, içerik kaydırılır.

## 9. Form, onay ve metin kuralları

- Alan doğrulaması alandan çıkınca yapılır, düğmeye basınca ilk hatalı alana kaydırılır. Hata alanın altında yazar ve nasıl düzeltileceğini söyler: "Başlık en az 10 karakter olmalı."
- Sunucudan dönen hata formdaki bilgileri silmez.
- Kullanıcıya "siz" diye hitap edilir. Düğmeler yaptığı işi söyler: "Tamam" yerine "Teklifi reddet".
- Silme, iptal, ret, kabul, ilan kapatma ve emlakçı çıkarma onay ister (NFR-08). Pencerenin başlığı işlemi, metni sonucunu söyler.
- Başarılı işlem altta kısa mesajla bildirilir: "Randevu onaylandı."

| Veri | Biçim |
|---|---|
| Para | `4.250.000 TL`; kiralıkta `18.500 TL / ay` |
| Tarih ve saat | `22 Aralık 2026 Salı`, listede `22 Ara 14.00` |
| Alan | `145 m²` |
| Telefon | `0532 123 45 67` |

Simge düğmelerinin ekran okuyucu etiketi, fotoğrafların "İlan fotoğrafı 1/8" gibi açıklaması olur.

## 10. Uçtan uca akışlar

**Emlakçının ofise katılması:** Ofis sahibi SCR-24'te davet gönderir → kişi müşteri olarak kaydolur → ana sayfadaki banttan e-postasını doğrular → davet bandı görünür (davetler doğrulamadan önce gösterilmez) → SCR-27'de kabul eder → menü yeniden giriş yapmadan emlakçı menüsüne döner.

**İlanın yayına alınması:** SCR-09 → SCR-08'de üç adım → "Yayına al" → uyan taleplerin sahiplerine bildirim gider → SCR-07 açılır.

**Yer gösterme:** Müşteri SCR-07 → SCR-13'te saat seçer → emlakçı bildirimden SCR-12'yi açar ve onaylar → müşteriye bildirim gider → randevu saatinden sonra emlakçı tamamlandı yapar.

**Teklif ve satış:** Müşteri SCR-07'de teklif verir → emlakçı SCR-15'te karşı teklif verir → müşteri onaylar → emlakçı kabul eder → ilan satıldı olur → sonuç SCR-29'daki raporlara yansır.

**Talep ve eşleşme:** Müşteri SCR-20'de talep oluşturur → SCR-21'de uyan ilanları görür → yeni ilan yayına alınınca bildirim alır → SCR-07'den randevu ister.

## 11. Bu dokümanda alınan yeni kararlar

K16–K18 2026-12-22, K38–K42, K72 ve K74 2027-01-01 tarihinde kabul edildi.

| No | Karar | Gerekçe |
|---|---|---|
| K16 | Bildirim ve profil alt menüde değil, üst çubukta. **Profil K42 ile alt menüye geçti** | Alt menüdeki beş yer günlük işlere kalır |
| K17 | İlan formu üç adımdır ve ikinci adımın sonunda taslak kaydedilir | Fotoğraflar kayıtlı bir ilana bağlanır, yarım ilan kaybolmaz |
| K18 | Ofis sahibinin alt menüsünde randevu ve teklif yoktur, ana sayfadan açılır | Ofis sahibi bunları yönetmez, yalnızca izler |
| K38 | Ana renk `#7040CC`; eski petrol yeşili kalkar | Öğrencinin kendi markasının dili |
| K39 | Uygulama ilk açılışta açık temayla gelir; koyu tema ve "Sistem" Ayarlar'da kalır | Tasarım açık tema üzerine kuruldu |
| K40 | Davetler, Emlakçılar sayfasının ikinci sekmesidir; `/invitations` adresi korunur | Ekip ve davet tek yerden yönetilir |
| K41 | Yazı tipi Roboto kalır, yeni paket eklenmez; logo ve çizimler projeye aittir | Lisans sorunu olmaz, uygulama büyümez |
| K42 | Profil her rolde alt menünün son sekmesidir; menü yine en fazla beş sekmedir | Seçilen tasarım böyle; menüden çıkan ekranlar ana sayfadan açılır |
| K72 | Ofiste çalışan kişinin adı ekranlarda "Emlakçı"dır; veritabanındaki değeri `agent` kalır | Kelime herkes için açık; "danışman" kimin kime danıştığı sorusunu doğuruyordu |
| K74 | Örnek ilan fotoğrafları, kapaklar ve logo Gemini ile üretilir; K41'in çizimlerle ilgili kısmının yerini alır | Öğrenci gerçekçi görsel istedi; var olmayan evler gösterildiği için telif ve kişisel veri sorunu olmaz |
