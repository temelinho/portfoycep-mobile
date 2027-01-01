# P-018: Arayüz yenileme

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Tasarım ve kod |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tamamlandı |
| **Çıktı** | `docs/design/`, `docs/05-ui-ux-guidelines.md`, `lib/`, `assets/`, `test/` |

## Öğrenci isteği

> şimdi arayüze gelelim şu an arayuz cok kotu hiç begenmedim gercek uygulama vibei vermiyor bana ait olan yazilim şirketi klasoru ve temeltechnology.com sitesindeki tasarımı baz alarak bana yeni tasaarım onerilerinde bulun 2 3 tane benim onayladıgım üzerinden mplementasyon yapacagız

## İnceleme

Öğrencinin kendi sitesi temeltechnology.com ve kaynak klasörü incelendi.

| Özellik | Sitedeki değer |
|---|---|
| Vurgu rengi | `#7040cc`, koyusu `#5b2eb1` |
| Metin | `#1d1d1f`, ikincil `#515154` ve `#6e6e73` |
| Açık zemin | Beyaz, `#fbfbfd`, lila tonlar |
| Gece yüzeyi | `#0a0e27`, vurgusu `#d6bdff` |
| Biçim | Hap düğmeler, 18–28 px köşeler, sıkı aralıklı iri başlıklar, renk geçişli vurgu |

Uygulamanın bugünkü eksikleri: logo ve marka yok, görsel yok, bütün öğeler aynı ağırlıkta, hazır Material görünümü.

## Öneriler

Üç öneri aynı dört ekranla çizildi: giriş, ana sayfa, danışmanlar, ilan ayrıntısı.

| Öneri | Fikir |
|---|---|
| A. Aydınlık | Beyaz ve lila zemin, renk geçişli başlıklar, hap düğmeler, havada duran menü |
| B. Gece | Üstte lacivert alan ve büyük rakamlar, altında beyaz sayfa, saat sıralı günlük işler |
| C. Vitrin | İlan fotoğrafı önde, mor yalnızca düğme ve seçili öğelerde |

Çizimlerdeki kişiler, ilanlar ve sayılar uydurmadır. İlan, teklif ve randevu alanları ilgili modüller yazılınca gerçek veriyle dolar.

## Seçim

> c1, c2, b3, c3 bunları begendim

Bu seçime göre Danışmanlar ekranı için B ve C birleştirildi (`70ec19c`). Öğrenci bunu değiştirdi:

> tasarım bu olacak ama danısmanlar kısmı kutu kutu değil alt alta liste olarak duracak

Mesajla birlikte C. Vitrin önerisinin dört ekranının görüntüsü gönderildi. Son tasarım bütünüyle C'dir, lacivert alan yoktur, danışmanlar alt alta listedir. Kalan ekranlar aynı dille çizildi: `docs/design/design-selected.html`.

## Uygulama promptu

### Amaç ve kapsam

Var olan 12 ekranı seçilen tasarıma geçir. Davranış, veri ve yetki değişmez.

Kapsam dışı: ilan, teklif ve randevu ekranları; bildirim zili; arama. Bunlar kendi modüllerinde bu tasarımla yazılır. Sahte veri gösterilmez.

### Kararlar

| No | Karar | Gerekçe |
|---|---|---|
| K38 | Ana renk `#7040CC`; eski petrol yeşili kalkar | Öğrencinin kendi markasının dili |
| K39 | Uygulama ilk açılışta açık temayla gelir; koyu tema ve "Sistem" Ayarlar'da kalır | Tasarım açık tema üzerine kuruldu |
| K40 | Davetler, Danışmanlar sayfasının ikinci sekmesidir; `/invitations` adresi korunur | Ekip ve davet tek yerden yönetilir |
| K41 | Yazı tipi Roboto kalır, yeni paket eklenmez; logo ve çizimler projeye aittir | Lisans sorunu olmaz, uygulama büyümez |
| K42 | Profil her rolde alt menünün son sekmesidir; menü yine en fazla beş sekmedir | Seçilen tasarım böyle; menüden çıkan ekranlar ana sayfadan açılır |

### Görsel dil

| Öğe | Değer |
|---|---|
| Zemin, metin, ikincil metin | `#FFFFFF`, `#1D1D1F`, `#6E6E73` |
| Açık lila yüzey | `#F5F2FB` |
| Köşe | Düğme ve alan 14, kart 18, alt sayfa 30 |
| Yazı | Karşılama 32, sayfa başlığı 26, sayı 28; hepsi kalın ve sıkı aralıklı |
| Koyu tema | Zemin `#0A0E27`, kart `#151A38`, vurgu `#D6BDFF` |

Kesin değerler `05`'in 7. bölümündedir.

Bütün metin ve zemin çiftleri en az 4,5:1 kontrast sağlar; bir test bunu hesaplar.

### Ekranlar

| Ekran | Değişiklik |
|---|---|
| Açılış | Logo ve uygulama adı |
| Giriş | Üstte ev çizimi, logo, "Doğru ev, doğru kişi."; alanlar simgeli |
| Kayıt, parola sıfırlama | Hesap türleri simgeli kartlar olur |
| Ana sayfa | Logo, selamlama, çizimli ofis kartı, danışman ve davet sayıları. İlan modülü gelince C2'deki ilan kartları eklenir. |
| Ana sayfa, diğer roller | Aynı düzen; davet, doğrulama ve bekleme kartları yeni biçimde |
| Danışmanlar, gönderilen davetler | Sayılı iki sekme, üstte "Davet et", alt alta kişi ve davet satırları |
| Danışman ayrıntısı | Büyük resim, iletişim satırları |
| Gelen davetler, ofis formu, profil, ayarlar | Yeni alan, kart ve düğme biçimi |
| Simge | Android ve tarayıcı simgesi yeni logo olur |

### Testler

- Var olan testler geçmeye devam eder. Yeri değişen öğeler için test yalnızca yeni yolu izler, beklenen davranış değişmez.
- Her ekran 360 dp genişlikte ve 1,3 kat yazıyla taşmadan açılır (TS-37); iki tema da denenir.
- Renk kontrastı testi eklenir.

### Adımlar

Her adım ayrı commit olur.

1. `05` dokümanı, tema, ölçüler, logo ve çizimler
2. Açılış, giriş, kayıt, parola sıfırlama
3. Ana sayfalar ve alt menü (Profil sekmesi)
4. Danışmanlar, danışman ayrıntısı, davetler
5. Ofis formu, profil, ayarlar, uygulama simgesi; Chrome'da iki temayla deneme

## Sonuç

**Adım 1: Renkler, ölçüler, logo ve çizimler (2027-01-01)**

- **Üretilen:** Yeni tema, `BrandMark` ve `BrandLogo`, kişiye göre baş harf renkleri, `assets/images/` içinde iki çizim, `05` dokümanında yeni görsel dil.
- **Değişen testler:** İlk açılıştaki tema K39 gereği "sistem" yerine "açık" bekleniyor.
- **Kontrol:** Analiz temiz, 287 test geçti. Kontrast testi artık vurgulu yüzeyleri, sayı kutularını ve baş harf renklerini de ölçüyor.

**Adım 2: Açılış, giriş, kayıt ve parola sıfırlama (2027-01-01)**

- **Üretilen:** Girişte çizim, logo ve "Doğru ev, doğru kişi." başlığı; kayıtta hesap türü kartları; alanlarda simgeler; açılışta yeni logo. `PageBar` ile geniş ekranda başlık içerikle aynı hizadadır, formlar en fazla 480 dp genişliktedir.
- **Kontrol:** Analiz temiz, 287 test geçti. Testlerin beklentisi değişmedi.

**Adım 3: Ana sayfalar ve alt menü (2027-01-01)**

- **Üretilen:** Çizimli ofis kartı, iki sayı kutusu, "Davet gönder" ve "Ofis bilgileri" satırları. Profil her rolde alt menünün son sekmesi (K42).
- **Değişen testler:** Menü artık her rolde olduğu için sekmelerin adı denetleniyor. Profil, üst çubuktaki resim yerine menüden açılıyor.
- **Kontrol:** Analiz temiz, 287 test geçti.

**Adım 4: Danışmanlar ve davetler (2027-01-01)**

- **Üretilen:** Sayılı iki sekme (K40), başlığın yanında "Davet et", danışmanlar ve davetler alt alta satır; yeni ayrıntı sayfası. Sekme değişince listeler yeniden okunmaz. Davet veya çıkarma sonrası sayılar yenilenir.
- **Değişen testler:** Listede artık yalnızca ilan sayısı yazıyor, telefon ayrıntıda denetleniyor. Davetler sayfasından geri düğmesi yerine menüyle çıkılıyor. Sekmeler için yeni test eklendi.
- **Kontrol:** Analiz temiz, 288 test geçti.

**Adım 5: Ofis formu, profil, ayarlar ve uygulama simgesi (2027-01-01)**

- **Üretilen:** Profilde büyük resim, ad ve ofis; "Ofis bilgileri", "Gelen davetler" ve "Ayarlar" satırları; ayarlarda simgeli tema seçimi; Android ve tarayıcı için yeni uygulama simgesi.
- **Değişen test:** Ayarlar, üst çubuk yerine profildeki satırdan açılıyor.
- **Kontrol:** Analiz temiz, 288 test geçti.

**Son deneme (2027-01-01)**

- **Giriş gerektirmeyen ekranlar:** Giriş ve kayıt tarayıcıda, açık temada denendi. Alçak ekranda çizim parola alanını kapatıyordu; çizim artık ekran boyuna göre küçülüyor ve bunun testi var.
- **Giriş gerektiren ekranlar:** Testlerdeki uydurma verilerle iki temada ve geniş ekranda çizdirilip incelendi. İki kusur bulundu ve düzeltildi: düğme yazıları temanın yazı tipini almıyordu, il ve ilçe kalın görünüyordu.
- **Kontrol:** Analiz temiz, 289 test geçti. Android simge dosyaları `aapt2` ile denetlendi.
- **Denenmeyenler:** Gerçek hesapla açılan ekranlar ve Android cihazda görünüm.
