# 02 – Fonksiyonel Gereksinimler

| | |
|---|---|
| **Durum** | Onaylandı |
| **Prompt** | [P-004](prompts/004-functional-requirements.md) |
| **Dayandığı doküman** | [01 – Proje Genel Bakış](01-project-overview.md) |

Bu doküman uygulamanın ne yapacağını tanımlar. Modül dokümanları, promptlar ve testler buradaki numaralara atıf yapar. Bir gereksinim kaldırılırsa numarası tekrar kullanılmaz.

**Roller:** OS = ofis sahibi (ekranlarda "Ofis yöneticisi"), ED = emlakçı, MS = mal sahibi, MÜ = müşteri

**Öncelik:** Z = zorunlu, İ = isteğe bağlı (zorunlular bittikten sonra yapılır)

## 1. Kimlik doğrulama ve rol yönetimi

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-AUTH-01 | Kullanıcı ad soyad, e-posta, telefon ve parola ile kaydolur ve hesap türünü seçer: ofis yöneticisi, emlakçı, müşteri veya mal sahibi. Tür yetki vermez; yeni hesabın rolü her zaman müşteridir. | Herkes | Z |
| FR-AUTH-02 | Kullanıcı e-posta ve parola ile giriş yapar. | Herkes | Z |
| FR-AUTH-03 | Kullanıcı çıkış yapar. Çıkıştan sonra korumalı ekranlara geri dönülemez. | Herkes | Z |
| FR-AUTH-04 | Oturum, uygulama kapatılıp açıldığında korunur. | Herkes | Z |
| FR-AUTH-05 | Kullanıcı e-postasına parola sıfırlama bağlantısı ister. | Herkes | Z |
| FR-AUTH-06 | Kullanıcı, e-postasına gönderilen bağlantıyla adresini doğrular. | Herkes | Z |
| FR-AUTH-07 | Giriş yapan kullanıcı, rolüne ait ana sayfaya ve menüye yönlendirilir. | Herkes | Z |
| FR-AUTH-08 | Kullanıcı kendi ad, telefon ve profil fotoğrafını günceller. Rolünü değiştiremez. | Herkes | Z |
| FR-AUTH-09 | Kayıt sırasında kişisel verilerin kullanımına ilişkin bilgilendirme gösterilir ve onay alınır. | Herkes | İ |

### Ofis ve davet

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-OFF-01 | Ofis yöneticisi hesabı açan ve henüz ofisi olmayan kullanıcı, yeni ofis oluşturur ve o ofisin sahibi olur. | MÜ | Z |
| FR-OFF-02 | Ofis sahibi ofis adı, telefon ve adres bilgilerini günceller. | OS | Z |
| FR-OFF-03 | Ofis sahibi, e-posta adresiyle emlakçı veya mal sahibi daveti oluşturur. | OS | Z |
| FR-OFF-04 | Davet edilen kullanıcı daveti uygulamada görür, kabul eder veya reddeder. Kabul edince rolü değişir. | MÜ, MS | Z |
| FR-OFF-05 | Ofis sahibi, yanıtlanmamış daveti iptal eder. | OS | Z |
| FR-OFF-06 | Ofis sahibi, ofisindeki emlakçıları listeler ve ayrıntılarını görür. | OS | Z |
| FR-OFF-07 | Ofis sahibi emlakçıyı ofisten çıkarır. Çıkarılan emlakçı müşteri rolüne döner. | OS | Z |

## 2. Portföy yönetimi

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-PRP-01 | Emlakçı ilanı taslak olarak oluşturur. | ED | Z |
| FR-PRP-02 | İlanda işlem türü (satılık, kiralık), mülk türü, fiyat, il, ilçe, alan, oda sayısı, açıklama ve özellikler tutulur. | ED | Z |
| FR-PRP-03 | Emlakçı ilana fotoğraf ekler, siler, sıralar ve kapak fotoğrafını seçer. | ED | Z |
| FR-PRP-04 | Emlakçı kendi ilanını, ofis sahibi ofisindeki tüm ilanları günceller. | OS, ED | Z |
| FR-PRP-05 | İlan yayına alınır, pasife çekilir veya satıldı/kiralandı olarak işaretlenir. | OS, ED | Z |
| FR-PRP-06 | Yalnızca taslak ilan silinir. Diğerleri pasife çekilir. | OS, ED | Z |
| FR-PRP-07 | Emlakçı mal sahibi kaydı (ad, telefon) oluşturur ve ilana bağlar. Mal sahibinin uygulama hesabı olması gerekmez. | OS, ED | Z |
| FR-PRP-08 | Hesabı bağlı mal sahibi, kendi mülklerini ve ilan durumlarını görüntüler. | MS | Z |
| FR-PRP-09 | Ofis sahibi bir ilanı ofisindeki başka bir emlakçıya devreder. | OS | Z |
| FR-PRP-10 | Fiyat ve durum değişiklikleri kim, ne zaman, eski ve yeni değer bilgisiyle kaydedilir. | OS, ED | Z |
| FR-PRP-11 | Açık adres ve mal sahibi bilgisi yalnızca ilanın emlakçısına ve ofis sahibine görünür. | OS, ED | Z |

## 3. Arama, filtreleme ve favoriler

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-SRC-01 | Giriş yapmış her kullanıcı, tüm ofislerin yayındaki ilanlarını listeler. | Herkes | Z |
| FR-SRC-02 | İlanlar işlem türü, mülk türü, il, ilçe, fiyat aralığı, oda sayısı ve en küçük alana göre filtrelenir. | Herkes | Z |
| FR-SRC-03 | Sonuçlar en yeni, artan fiyat veya azalan fiyata göre sıralanır. | Herkes | Z |
| FR-SRC-04 | Sonuçlar 20'şerlik sayfalar hâlinde, kaydırdıkça yüklenir. | Herkes | Z |
| FR-SRC-05 | Kullanıcı ilan numarasıyla arama yapar. | Herkes | Z |
| FR-SRC-06 | İlanlar özelliklere (asansör, balkon, otopark vb.) göre filtrelenir. | Herkes | İ |
| FR-SRC-07 | Müşteri ilanı favorilere ekler, çıkarır ve favorilerini listeler. | MÜ | Z |

İlan başlığında ve açıklamasında serbest metin araması yapılmaz; Firestore bunu desteklemez ve arama servisleri ek altyapı gerektirir.

## 4. Randevular

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-APT-01 | Müşteri, yayındaki bir ilan için gün ve saat seçerek yer gösterme randevusu ister. | MÜ | Z |
| FR-APT-02 | Emlakçı randevu talebini onaylar veya gerekçe yazarak reddeder. | ED | Z |
| FR-APT-03 | Müşteri veya emlakçı, saati gelmemiş randevuyu gerekçe yazarak iptal eder. | ED, MÜ | Z |
| FR-APT-04 | Emlakçı, saati geçmiş onaylı randevuyu tamamlandı olarak işaretler ve not ekler. | ED | Z |
| FR-APT-05 | Müşteri ve emlakçı kendi randevularını yaklaşan ve geçmiş olarak listeler. | ED, MÜ | Z |
| FR-APT-06 | Ofis sahibi ofisindeki tüm randevuları görür. | OS | Z |
| FR-APT-07 | Mal sahibi kendi mülküne ait randevuların tarihini ve durumunu görür, müşterinin iletişim bilgisini göremez. | MS | Z |
| FR-APT-08 | Emlakçı, uygulamayı kullanmayan müşterisi için doğrudan onaylı randevu oluşturur. | ED | İ |

## 5. Teklifler

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-OFR-01 | Müşteri, yayındaki bir ilana tutar ve isteğe bağlı not ile teklif verir. | MÜ | Z |
| FR-OFR-02 | Emlakçı teklifi kabul eder, reddeder veya karşı teklif verir. | ED | Z |
| FR-OFR-03 | Müşteri karşı teklifi onaylar, yeni tutar önerir veya teklifini geri çeker. | MÜ | Z |
| FR-OFR-04 | Teklifteki her tutar değişikliği, kimin yaptığı ve zamanıyla geçmişte görünür. | OS, ED, MS, MÜ | Z |
| FR-OFR-05 | Müşteri yalnızca kendi tekliflerini görür. Başkasının teklifini veya tutarını göremez. | MÜ | Z |
| FR-OFR-06 | Mal sahibi kendi mülküne gelen teklifleri görüntüler; kabul, ret veya karşı teklif yapamaz. | MS | Z |
| FR-OFR-07 | Ofis sahibi ofisindeki tüm teklifleri görür. | OS | Z |

## 6. Müşteriler, talepler ve eşleştirme

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-CRM-01 | Emlakçı müşteri kaydı oluşturur, günceller, listeler ve not ekler. | ED | Z |
| FR-CRM-02 | Emlakçı, kendisine randevu veya teklif gönderen uygulama kullanıcısını müşteri listesine ekler. | ED | Z |
| FR-CRM-03 | Müşteri ayrıntısında o müşterinin ilgili emlakçıyla olan randevuları ve teklifleri görünür. | OS, ED | Z |
| FR-REQ-01 | Müşteri aradığı mülk için işlem türü, mülk türü, il, ilçe, fiyat aralığı ve en az oda sayısı içeren talep oluşturur. | MÜ | Z |
| FR-REQ-02 | Müşteri talebini günceller, duraklatır, yeniden etkinleştirir veya kapatır. | MÜ | Z |
| FR-REQ-03 | Müşteri, talebine uyan yayındaki ilanları listeler. | MÜ | Z |
| FR-REQ-04 | Emlakçı, ilanına uyan etkin talepleri ölçütleriyle görür; talep sahibinin adını ve iletişim bilgisini göremez. | ED | Z |

## 7. Bildirimler

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-NTF-01 | Aşağıdaki tablodaki olaylarda ilgili kullanıcıya uygulama içi bildirim oluşur. | Herkes | Z |
| FR-NTF-02 | Kullanıcı yalnızca kendi bildirimlerini en yeniden eskiye listeler. | Herkes | Z |
| FR-NTF-03 | Okunmamış bildirim sayısı ana sayfada gerçek zamanlı görünür. | Herkes | Z |
| FR-NTF-04 | Bildirime dokununca okundu olur ve ilgili kayıt açılır. | Herkes | Z |
| FR-NTF-05 | Kullanıcı bildirimini siler veya tümünü okundu yapar. | Herkes | Z |

| Olay | Bildirim alan |
|---|---|
| Yeni randevu talebi | Emlakçı |
| Randevu onaylandı veya reddedildi | Müşteri |
| Randevu iptal edildi | Karşı taraf |
| Yeni teklif veya müşteriden yeni tutar | Emlakçı, mal sahibi |
| Karşı teklif, kabul veya ret | Müşteri, mal sahibi |
| Etkin talebe uyan ilan yayına alındı | Müşteri |
| Davet kabul veya reddedildi | Ofis sahibi |
| İlan devredildi | Yeni emlakçı |

Mal sahibine bildirim, ancak uygulama hesabı bağlıysa gider. Davet edilen kişi daveti bildirim olarak değil, e-posta adresiyle eşleşen davetler listesinde görür.

## 8. Raporlar

| No | Gereksinim | Rol | Öncelik |
|---|---|---|---|
| FR-RPT-01 | Ofis sahibi, ilanların durumlarına göre sayısını görür. | OS | Z |
| FR-RPT-02 | Ofis sahibi emlakçı bazında ilan, tamamlanan randevu, teklif ve sonuçlanan işlem sayılarını karşılaştırır. | OS | Z |
| FR-RPT-03 | Emlakçı aynı sayıları yalnızca kendisi için görür. | ED | Z |
| FR-RPT-04 | Raporlar bu ay, son 3 ay ve bu yıl olarak filtrelenir. | OS, ED | Z |
| FR-RPT-05 | Ofis sahibi, ofisteki son işlemlerin kaydını görür. | OS | İ |

## 9. Durumlar ve geçişler

### İlan

| Mevcut durum | Yeni durum | Yapan |
|---|---|---|
| Taslak | Yayında | ED, OS |
| Yayında | Pasif | ED, OS |
| Pasif | Yayında | ED, OS |
| Yayında | Satıldı veya Kiralandı | ED, OS |
| Satıldı veya Kiralandı | Yayında (anlaşma bozulursa, gerekçeyle) | ED, OS |

### Randevu

| Mevcut durum | Yeni durum | Yapan |
|---|---|---|
| – | Beklemede | MÜ |
| Beklemede | Onaylandı veya Reddedildi | ED |
| Beklemede veya Onaylandı | İptal edildi | ED, MÜ |
| Onaylandı | Tamamlandı | ED |
| – | Onaylandı (uygulamayı kullanmayan müşteri için, FR-APT-08) | ED |

Ofis sahibi randevuları tek tek yönetmez; yalnızca ilanı kapattığında BR-13 gereği ilgili randevular iptal edilir.

### Teklif

| Mevcut durum | Yeni durum | Yapan |
|---|---|---|
| – | Beklemede (sıra emlakçıda) | MÜ |
| Beklemede | Karşı teklif (sıra müşteride) | ED |
| Karşı teklif | Beklemede (müşteri karşı teklifi onayladı veya yeni tutar önerdi) | MÜ |
| Beklemede | Kabul edildi | ED |
| Beklemede veya Karşı teklif | Reddedildi | ED |
| Beklemede veya Karşı teklif | Geri çekildi | MÜ |

Kesin kabulü her zaman emlakçı verir. Müşteri karşı teklifi onayladığında teklif, karşı teklifin tutarıyla emlakçının son onayına döner. Ofis sahibi teklifleri tek tek yönetmez; yalnızca ilanı kapattığında BR-13 gereği açık teklifler reddedilir.

### Müşteri talebi

| Mevcut durum | Yeni durum | Yapan |
|---|---|---|
| – | Etkin | MÜ |
| Etkin | Duraklatıldı | MÜ |
| Duraklatıldı | Etkin | MÜ |
| Etkin veya Duraklatıldı | Kapatıldı | MÜ |

## 10. İş kuralları

| No | Kural |
|---|---|
| BR-01 | Bir kullanıcının aynı anda tek rolü vardır. Emlakçı ve ofis sahibi tek ofise bağlıdır. Hesap türü kayıtta seçilir ve değişmez: ofis yöneticisi emlakçı, emlakçı ofis yöneticisi olamaz (K32, K34). |
| BR-02 | Mal sahibinin birden fazla ofiste kaydı olabilir. |
| BR-03 | Davet yalnızca davetteki e-posta ile kaydolmuş ve e-postasını doğrulamış kullanıcı tarafından kabul edilir. Emlakçı davetini yalnızca emlakçı hesabı, mal sahibi davetini yalnızca müşteri veya mal sahibi hesabı kabul edebilir. |
| BR-04 | Üzerinde taslak, yayında veya pasif ilan bulunan emlakçı ofisten çıkarılamaz; ilanları önce başka bir emlakçıya devredilir. |
| BR-05 | İlan; zorunlu alanları dolu, en az bir fotoğrafı ve bağlı bir mal sahibi kaydı varsa yayına alınır. |
| BR-06 | Randevu ve teklif yalnızca yayındaki ilana oluşturulur. |
| BR-07 | Randevular 60 dakikadır ve 09.00–18.00 arasında tam saatte başlar. |
| BR-08 | Randevu en erken 2 saat, en geç 30 gün sonrası için istenir. |
| BR-09 | Bir emlakçının aynı saatte birden fazla onaylı randevusu olamaz. Aynı saate birden fazla talep gelebilir; çakışma onay anında engellenir. |
| BR-10 | Müşterinin bir ilanda aynı anda en fazla bir açık teklifi olur. Reddedilen veya geri çekilen tekliften sonra yeniden teklif verebilir; pazarlık aynı teklif kaydında devam eder. |
| BR-11 | Sırası gelmeyen taraf teklif tutarını değiştiremez. |
| BR-12 | Teklif kabul edilince ilan satılıksa satıldı, kiralıksa kiralandı olur; ilandaki diğer açık teklifler reddedilir ve bekleyen veya onaylı, saati gelmemiş randevular iptal edilir. Bu değişikliklerin tamamı birlikte uygulanır. |
| BR-13 | Emlakçı ilanı doğrudan satıldı veya kiralandı yaptığında da BR-12'deki kapatma işlemleri uygulanır. |
| BR-14 | İlan pasife çekilince mevcut randevu ve teklifler korunur, yenisi oluşturulamaz. Pasif ilandaki teklif, ilan yeniden yayına alınmadan kabul edilemez. |
| BR-15 | İlan devredilince saati gelmemiş randevular ve açık teklifler de yeni emlakçıya geçer. Yeni emlakçının onaylı randevusuyla çakışma varsa devir yapılmaz ve çakışan saat gösterilir. |
| BR-16 | Bir müşterinin en fazla 5 etkin veya duraklatılmış talebi olur. |
| BR-17 | İşlem kayıtları değiştirilemez ve silinemez. |
| BR-18 | Açık teklifi, saati gelmemiş randevusu veya kapatılmamış talebi olan müşteri ofis kuramaz ve davet kabul edemez; önce bunları sonlandırır. |
| BR-19 | Satıldı veya kiralandı durumundan yayına dönen ilanda, kapatılmış teklif ve randevular yeniden açılmaz. |
| BR-20 | Favori, randevu, teklif ve talep yalnızca "müşteri veya mal sahibi" türündeki hesapla oluşturulur. Ofise katılmamış emlakçı ve ofisini kurmamış yönetici, rolleri müşteri olsa da yalnızca ilanlara bakar (K73). |

## 11. Alan doğrulama

| Alan | Kural |
|---|---|
| Ad soyad | 3–60 karakter |
| E-posta | Geçerli biçimde |
| Kişi telefonu | 05 ile başlayan 11 hane |
| Ofis telefonu | 0 ile başlayan 11 hane |
| Ofis adı | 3–60 karakter (K28) |
| Ofis adresi | 10–200 karakter (K28) |
| Parola | En az 8 karakter, en az bir harf ve bir rakam |
| İlan başlığı | 10–80 karakter |
| İlan açıklaması | 20–2000 karakter |
| Fiyat ve teklif tutarı | 1–1.000.000.000 arası tam sayı, Türk lirası |
| Alan | 1–100.000 m² |
| Fotoğraf | İlan başına 1–10 adet; her biri küçültüldükten sonra en fazla 200 KB |
| Gerekçe ve not | En fazla 500 karakter; gerekçe zorunluysa en az 5 karakter |
| Fiyat aralığı | En düşük değer en yüksek değerden büyük olamaz |

Doğrulama hem formda hem Firestore Security Rules içinde yapılır. Parola kuralı yalnızca Firebase Authentication ve form tarafında uygulanır.

## 12. Fonksiyonel olmayan gereksinimler

| No | Gereksinim |
|---|---|
| NFR-01 | Her yetki kuralı arayüzden bağımsız olarak Firestore Security Rules ile de uygulanır. |
| NFR-02 | Veri gösteren her ekranda yükleniyor, hata ve boş durumları bulunur. Hata durumunda tekrar deneme seçeneği olur. |
| NFR-03 | Hata mesajları Türkçedir ve teknik hata kodu göstermez. |
| NFR-04 | Listeler en fazla 20 kayıtlık sayfalarla okunur; listede tam boy fotoğraf yüklenmez. |
| NFR-05 | İnternet yokken kullanıcı bilgilendirilir. Daha önce yüklenmiş veriler görüntülenebilir. Randevu onayı ve teklif kabulü çevrimdışı yapılamaz. |
| NFR-06 | Arayüz 360 dp genişlikten itibaren taşma olmadan çalışır; dokunma alanları en az 48 dp'dir. |
| NFR-07 | Uygulama açık ve koyu temayı destekler. |
| NFR-08 | Silme, iptal, ret ve kabul işlemlerinden önce onay istenir. |
| NFR-09 | Günlük kullanım Firebase ücretsiz planının sınırlarını aşmayacak şekilde tasarlanır. |

## 13. Kabul senaryoları

| No | Senaryo | Beklenen sonuç | İlgili |
|---|---|---|---|
| AC-01 | Yeni kullanıcı kaydolur. | Müşteri ana sayfası açılır. | FR-AUTH-01, FR-AUTH-07 |
| AC-02 | Müşteri kendi kullanıcı belgesindeki rolü uygulama dışından değiştirmeyi dener. | Backend reddeder. | FR-AUTH-08, NFR-01 |
| AC-03 | Emlakçı daveti, e-postası doğrulanmış kullanıcı tarafından kabul edilir. | Kullanıcı emlakçı olur ve ofise bağlanır. | FR-OFF-04, BR-03 |
| AC-04 | Emlakçı fotoğrafsız ilanı yayına almayı dener. | Eksik alan gösterilir, ilan taslak kalır. | BR-05 |
| AC-05 | Emlakçı, başka bir emlakçının ilanını güncellemeyi dener. | Backend reddeder. | FR-PRP-04, NFR-01 |
| AC-06 | Emlakçı, aynı saatteki ikinci randevu talebini onaylamayı dener. | İşlem engellenir, çakışma bildirilir. | BR-09 |
| AC-07 | Müşteri karşı teklifi onaylar, emlakçı kabul eder. | İlan satıldı olur, diğer açık teklifler reddedilir. | FR-OFR-03, BR-12 |
| AC-08 | Müşteri, başka bir müşterinin teklifini okumayı dener. | Backend reddeder. | FR-OFR-05 |
| AC-09 | Mal sahibi teklifi kabul etmeyi dener. | Arayüzde seçenek yoktur, backend isteği reddeder. | FR-OFR-06 |
| AC-10 | Müşterinin etkin talebine uyan bir ilan yayına alınır. | Müşteri uygulama içi bildirim alır. | FR-NTF-01, FR-REQ-01 |
| AC-11 | Ofis sahibi, başka bir ofisin teklif ve randevularını okumayı dener. | Backend reddeder. | FR-OFR-07, FR-APT-06 |
| AC-12 | Ofis sahibi, üzerinde ilan olan emlakçıyı çıkarmayı dener. | İşlem engellenir, ilanların devri istenir. | BR-04 |

## 14. Bu dokümanda alınan yeni kararlar

Aşağıdakiler `01` dokümanında yoktu, gereksinimler yazılırken ortaya çıktı. Hepsi 2026-12-22 tarihinde kabul edildi.

| No | Karar | Gerekçe |
|---|---|---|
| K5 | Ofis sahibi rolü doğrudan atamaz, e-posta ile davet gönderir ve kullanıcı kabul eder | Kimsenin rolü haberi olmadan değişmez; ofis sahibinin tüm kullanıcıları görmesi gerekmez |
| K6 | Teklifi mal sahibi değil, onun adına emlakçı kabul eder | `01` dokümanında mal sahibi yalnızca görüntüler; mal sahibinin hesabı olmayabilir |
| K7 | Randevular 60 dakikalık sabit saatlerdir | Sunucu kodu olmadan çakışma, güvenlik kurallarıyla engellenebilir |
| K8 | Müşteri talepleri emlakçılara kimliksiz gösterilir | Kişisel veri, müşteri kendisi iletişime geçmeden paylaşılmaz |

## 15. Sonraki dokümanlara etkisi

**04 – Veritabanı tasarımı**

- Firestore bir belgenin alanlarını role göre gizleyemez. Bu yüzden şu bilgiler ana belgeden ayrı belgelerde tutulmalıdır: ilanın açık adresi ve mal sahibi bilgisi (FR-PRP-11), randevu ve teklifteki müşteri iletişim bilgisi (FR-APT-07), talep sahibinin adı ve iletişim bilgisi (FR-REQ-04).
- Planlanan 16 koleksiyona davetler için bir koleksiyon eklenmelidir (FR-OFF-03).
- Teklif geçmişi için ayrı kayıt gerekir (FR-OFR-04).
- Randevu saati ve açık teklif tekilliği, belge kimliğiyle garanti edilebilecek şekilde tasarlanmalıdır (BR-09, BR-10).

**06 – Yetkilendirme**

- Sunucu kodu olmadığı için bildirimleri işlemi yapan kullanıcının uygulaması oluşturur. Kurallar, kullanıcının yalnızca gerçekten taraf olduğu bir işlem için bildirim yazmasına izin vermelidir.
- Security Rules sorgu çalıştıramaz, yalnızca kimliği bilinen belgeleri okuyabilir. BR-04, BR-16 ve BR-18 gibi "kaç kayıt var" kontrolleri için sayaç alanı kullanılmalı ya da kontrolün yalnızca istemcide yapıldığı açıkça yazılmalıdır.
- BR-12 birden fazla belgeyi değiştirir; tek bir toplu yazma ile yapılmalı ve kurallar bu değişiklikleri birlikte doğrulamalıdır.
