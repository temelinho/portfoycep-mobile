# 01 – Proje Genel Bakış

| | |
|---|---|
| **Proje** | PortföyCep – Emlak Ofisi Portföy ve Müşteri Yönetimi |
| **Durum** | Onaylandı |
| **Prompt** | [P-003](prompts/003-project-overview.md) |

## 1. Problem

Emlak ofisleri ilanları, müşterileri ve randevuları çoğunlukla WhatsApp, defter ve Excel üzerinden takip eder. Bunun sonucunda:

- Aynı mülkün fiyatı ve durumu danışmanlar arasında farklı bilinir.
- Randevular çakışır veya unutulur.
- Mal sahibi, mülküyle ilgili gelişmeleri ancak telefonla sorarak öğrenir.
- Ofis sahibi, hangi danışmanın ne yaptığını ölçemez.

## 2. Amaç

Ofis sahibi, danışman, mal sahibi ve müşterinin aynı güncel veriyle çalıştığı, herkesin yalnızca yetkili olduğu bilgiyi gördüğü bir mobil uygulama geliştirmek.

## 3. Roller

| Rol | İhtiyacı | Sorumluluğu |
|---|---|---|
| **Ofis sahibi** | Ofisin tamamını görmek ve yönetmek | Ofis bilgileri, danışman yönetimi, tüm portföy, raporlar |
| **Emlak danışmanı** | Kendi işini tek yerden yürütmek | Kendi ilanları, müşterileri, randevuları ve teklifleri |
| **Mal sahibi** | Mülkünün durumunu izlemek | Kendi mülklerini, randevularını ve gelen teklifleri görüntülemek |
| **Müşteri** | Uygun mülkü bulmak | İlan arama, favori, talep, randevu ve teklif oluşturma |

Rollerin işlem bazındaki yetkileri `06-authentication-authorization.md` dokümanında tanımlanır.

## 4. Modüller

| Modül | Görevi |
|---|---|
| Kimlik doğrulama ve rol yönetimi | Kayıt, giriş, oturum ve role göre erişim |
| Portföy yönetimi | İlan ekleme, güncelleme, durum ve fotoğraf yönetimi |
| Arama ve filtreleme | İlanları konum, fiyat, tür ve özelliğe göre bulma |
| Randevular | Yer gösterme talebi, onayı ve takvimi |
| Teklifler | Teklif, karşı teklif, kabul ve ret takibi |
| Müşteri talepleri ve eşleştirme | Aranan mülk özelliklerini uygun ilanlarla eşleştirme |
| Bildirimler | Randevu, teklif ve eşleşme gelişmelerini haber verme |
| Raporlar | Ofis ve danışman bazında ilan, randevu ve teklif istatistikleri |

## 5. Ana iş akışı

1. Danışman, mal sahibinin mülkünü portföye ekler ve ilanı yayına alır.
2. Müşteri ilanı bulur veya talebiyle eşleştiği için bildirim alır.
3. Müşteri randevu ister, danışman onaylar.
4. Müşteri teklif verir. Danışman süreci yürütür, mal sahibi teklifi görür.
5. Teklif kabul edilince ilan satıldı veya kiralandı durumuna geçer.
6. Sonuç, ofis sahibinin raporlarına yansır.

## 6. Kapsam dışı

- Ödeme, kapora ve komisyon tahsilatı
- Tapu işlemleri ve elektronik imzalı sözleşme
- Sahibinden gibi ilan sitelerine otomatik ilan aktarma
- Uygulama içi anlık mesajlaşma
- Web yönetim paneli ve web sürümü (Chrome yalnızca geliştirme sırasında kullanılır, K22)
- iOS sürümü (hedef platform Android)

## 7. Ders gereksinimlerinin karşılığı

| Gereksinim | Projedeki karşılığı | Ayrıntı |
|---|---|---|
| En az 15 koleksiyon | 17 ana, 6 alt koleksiyon | `04-database-design.md` |
| En az 15 ekran | 31 ekran | `05-ui-ux-guidelines.md` |
| Online backend | Firebase Authentication ve Cloud Firestore | `03-technical-architecture.md` |
| Kimlik doğrulama | Firebase Authentication | `06-authentication-authorization.md` |
| Backend tarafında yetkilendirme | Firestore Security Rules | `06-authentication-authorization.md` |
| Çoklu rol | 4 rol | `06-authentication-authorization.md` |
| Mobil platform | Android | `03-technical-architecture.md` |
| PDD | `docs/` ve numaralı prompt kaydı | `prompts/README.md` |

## 8. Kararlar

Bu kararlar veri modelini ve güvenlik kurallarını etkiler.

| No | Konu | Karar | Gerekçe | Durum |
|---|---|---|---|---|
| K1 | Ofis sayısı | Birden fazla ofis; her danışman tek bir ofise bağlı | `offices` koleksiyonu anlam kazanır ve ofisler arası veri ayrımı güvenlik kurallarında gösterilebilir | Kabul edildi (2026-12-22) |
| K2 | Rol atama | Herkes müşteri rolüyle kaydolur, hesap türü yalnızca hangi role geçebileceğini belirler (K32, K33). Danışman ve mal sahibi rolünü ofis sahibi atar | Kendine yetki verme açığını önler | Kabul edildi (2026-12-22) |
| K3 | İlk ofis sahibi | Kullanıcı ofis oluşturur ve yalnızca o ofisin sahibi olur | Elle veritabanı müdahalesi gerekmez | Kabul edildi (2026-12-22) |
| K4 | Altyapı maliyeti | Yalnızca ücretsiz hizmetler kullanılır | Ücretli plan ve kart tanımlama istenmiyor | Kabul edildi (2026-12-22) |

### K4'ün sonuçları

| İhtiyaç | Çözüm |
|---|---|
| Kimlik doğrulama ve veri | Firebase Spark planı: Authentication ve Cloud Firestore |
| İlan fotoğrafları | Cihazda küçültülür (hedef en fazla 200 KB) ve `property_images` koleksiyonunda her fotoğraf ayrı belge olarak tutulur |
| Bildirimler | `notifications` koleksiyonu gerçek zamanlı dinlenir; bildirim uygulama açıkken görünür |
| Sunucu kodu | Yalnızca davet e-postası gönderen, bu bilgisayarda çalışan `tool/mailer` (K36). Başka bir iş için zorunlu olursa Vercel'in ücretsiz Hobby planında bir fonksiyon eklenir |

Uyulması gereken sınırlar:

- Firestore belgesi en fazla 1 MiB olabilir. Fotoğraflar bu yüzden ilan belgesine gömülmez.
- Firestore ücretsiz kotası 1 GiB depolama, günde 50.000 okuma ve 20.000 yazmadır. Listeler sayfalanır; listede yalnızca küçük kapak görseli yüklenir.
- Cloud Storage ve Cloud Functions Blaze planı istediği için kullanılmaz.

Vercel ancak uygulama kapalıyken anlık bildirim göndermek gibi istemcide güvenle yapılamayan bir iş çıkarsa eklenir. Eklenirse fonksiyon, isteği yapanın Firebase kimliğini ve rolünü kendisi doğrulamalıdır; çünkü Admin SDK, Firestore Security Rules'u atlar. Servis hesabı anahtarı yalnızca Vercel ortam değişkeninde tutulur, repoya eklenmez.
