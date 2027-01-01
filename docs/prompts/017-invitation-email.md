# P-017: Davet e-postası

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman ve kod |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Bitti |
| **Çıktı** | `docs/`, `tool/mailer/`, `lib/`, `test/`, `.github/workflows/` |

## Öğrenci isteği

> 1. e posta apisi ekleyelim locala oradan otomatik biz ekle diyince mail gitsin

"Ekle diyince", "Davet et" düğmesine basınca olarak anlaşıldı.

## Referans dokümanlar

- `docs/01-project-overview.md`: K4
- `docs/03-technical-architecture.md`: 1. ve 2. bölüm
- `docs/modules/02-office-invitations.md`: K30, SCR-26

## Prompt

### Amaç ve kapsam

Ofis yöneticisi davet gönderince, davet edilen kişiye otomatik olarak Türkçe bir e-posta gitsin. E-postayı bu bilgisayarda çalışan küçük bir sunucu göndersin.

Kapsam dışı: sunucuyu internete taşımak, telefondaki uygulamadan e-posta göndermek, hesap doğrulama e-postaları (onları Firebase gönderir), daha önce gönderilmiş davetler.

### Değişen kararlar

| No | Karar | Gerekçe |
|---|---|---|
| K36 | Davet e-postasını yerelde çalışan `tool/mailer` sunucusu gönderir; K30'un yerini alır | Öğrenci isteği. Gmail ücretsizdir, K4'teki maliyet kuralı bozulmaz |
| K37 | Sunucu yardımcıdır: kapalıyken davet yine oluşur, yalnızca e-posta gitmez | Davetin geçerliliği Firestore kurallarına bağlı kalır |

### Sunucu

- Node.js, tek uç nokta: `POST /invitations/{id}/email`. Yalnızca `127.0.0.1:5700` adresini dinler.
- E-posta, öğrencinin Gmail hesabından uygulama parolasıyla gönderilir. Adres ve parola `tool/mailer/.env` dosyasındadır; dosya repoya girmez, örneği `.env.example` olur.
- E-postada ofisin adı, önerilen rol ve yapılacaklar yazar: uygulamada hangi e-posta ve hangi hesap türüyle kaydolunacağı, adresin doğrulanması, davetin kabulü. Uygulama henüz internette olmadığı için bağlantı konmaz.

### Yetkilendirme

- Uygulama yalnızca davetin kimliğini ve kullanıcının Firebase oturum anahtarını gönderir. Alıcı adresi ve metin istekten alınmaz.
- Sunucu daveti ve kullanıcıyı bu anahtarla Firestore'dan okur; böylece erişimi güvenlik kuralları denetler. Servis hesabı anahtarı gerekmez.
- Kullanıcı davetin ofisinin yöneticisi değilse veya davet beklemiyorsa e-posta gitmez.
- Aynı davet için bir kez gönderilir. "Yeniden davet et" yeni bir davet oluşturduğu için yeniden gönderir.
- `example.com` adreslerine (demo verisi) gönderilmez.
- Tarayıcıdan yalnızca `http://localhost:5600` adresindeki uygulama erişebilir.

### Uygulama

- `MailService` (`lib/services/`) sunucuya isteği atar, en çok 10 saniye bekler. Adres derlemede `MAIL_SERVER_URL` ile verilir; verilmezse e-posta özelliği kapalıdır ve bugünkü mesaj kalır.

| Durum | Mesaj |
|---|---|
| E-posta gitti | "Davet gönderildi, e-posta iletildi." |
| Davet oluştu, e-posta gitmedi | "Davet oluşturuldu ama e-posta gönderilemedi. Kendisine haber verin." |
| Sunucu adresi verilmemiş | Bugünkü mesaj |

### Yeni paketler

| Paket | Nerede | Neden |
|---|---|---|
| `nodemailer` 11.4.1 | `tool/mailer/` | SMTP ile e-posta gönderir |
| `http` | Uygulama | Sunucuya istek atar; bugün başka paketlerin bağımlılığı olarak zaten iniyor |

### Testler

- Sunucu: oturumsuz istek, başka ofisin yöneticisi, danışman, yanıtlanmış davet, ikinci istek, `example.com` adresi, yabancı site ve başarılı gönderim. Testler gerçek e-posta göndermez, GitHub Actions'ta da çalışır.
- Uygulama: üç mesajın her biri, sunucu kapalıyken davetin oluşması, zaman aşımı.

### Adımlar

Her adım ayrı commit olur.

1. Kararları dokümanlara işle.
2. Sunucuyu ve testlerini yaz.
3. Uygulamaya bağla, testlerini yaz.
4. Gerçek bir davetle dene.

### Öğrencinin yapacağı

1. Google hesabında iki adımlı doğrulamayı açmak ve bir uygulama parolası oluşturmak.
2. Adresi ve parolayı `tool/mailer/.env` dosyasına kendisi yazmak. Parola sohbete yazılmaz.

Davet alan kişi bu Gmail adresini gönderen olarak görür.

## Sonuç

- **Öğrenci sorusu:** "ücretsiz değil mi bu ve sınırsız". Yanıt: ücretsiz, ama Gmail günde yaklaşık 500 e-postayla sınırlar.
- **Onay:** "onaylıyorum, başla" (2027-01-01)

**Adım 1: Dokümanlar (2027-01-01)**

- **Üretilen:** K36 ve K37; `01`, `03`, `06` ve modül dokümanındaki karşılıkları, TS-44 ve TS-45.

**Adım 2: E-posta sunucusu (2027-01-01)**

- **Üretilen:** `tool/mailer/`: `server.js` (ayarlar ve Gmail), `app.js` (istek denetimi), `invitations.js` (Firestore'dan okuma), `message.js` (e-posta metni); GitHub Actions'ta `mailer` işi.
- **Sınırı:** "Bir kez gönderilir" bilgisi bellektedir, sunucu yeniden başlayınca silinir.
- **Test:** 13 sunucu testinin hepsi geçti. Testlerde Gmail ve Firestore'un yerine sahteleri kullanıldı, gerçek gönderim henüz denenmedi.
- **Hata ve düzeltme:** Paket kurulumu başarısız olduğu hâlde `bcb1215` gönderildi; `package-lock.json` eksik olduğu için GitHub'daki `mailer` işi geçemez. Kurulum klasörün içinde yinelendi, kilit dosyası ayrı commit'le eklendi.

**Adım 3: Uygulama (2027-01-01)**

- **Üretilen:** `MailService`, `MailResult`, davet panelinde ve "Yeniden davet et"te e-posta sonucu. Sunucu adresi verilen sürümde panel "Kendisine e-posta gönderilir." yazar.
- **Test:** `dart analyze` uyarısız, 287 uygulama testinin hepsi geçti.
- **Denenmeyen:** Gerçek e-posta. Gmail ayarını öğrenci yapacak.

**Adım 4: Gerçek davetle deneme (2027-01-01)**

- **Öğrenci bildirimi:** "E-posta geldi"
- **Denenen:** Gmail ayarı öğrenci tarafından yapıldı. Ofis hesabıyla Chrome'dan gönderilen davet sunucuya ulaştı, e-posta gerçek bir adrese geldi.
- **Denenmeyen:** "Yeniden davet et" ile gerçek gönderim ve mal sahibi daveti; ikisi de yalnızca testlerle doğrulandı.
