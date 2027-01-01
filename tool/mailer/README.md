# E-posta sunucusu

Davet edilen kişiye e-posta gönderir (K36). Yalnızca bu bilgisayarda çalışır; kapalıyken davetler yine oluşur (K37).

## Ayar

1. Google hesabında iki adımlı doğrulamayı açın.
2. [Uygulama parolası](https://myaccount.google.com/apppasswords) oluşturun.
3. `.env.example` dosyasını `.env` adıyla kopyalayıp adresi ve parolayı yazın. `.env` repoya girmez (AR-28).

Parola sızarsa aynı sayfadan silin; Google hesabının asıl parolası etkilenmez.

## Çalıştırma

```bash
npm ci
npm start
```

Uygulama sunucunun adresiyle derlenir ve `http://localhost:5600` adresinde açılır:

```bash
flutter build web --dart-define=MAIL_SERVER_URL=http://127.0.0.1:5700
```

## Nasıl çalışır

`POST /invitations/{id}/email` isteği kullanıcının Firebase oturum anahtarını taşır. Sunucu daveti bu anahtarla Firestore'dan okur, yani güvenlik kurallarına tabidir. Alıcı ve metin istekten alınmaz.

- Yalnızca davetin ofisinin yöneticisi, bekleyen davet için gönderebilir.
- Aynı davet bir kez gönderilir. Bu bilgi bellekte durur, sunucu yeniden başlayınca silinir.
- `example.com` adreslerine gönderilmez.
- Gmail günde yaklaşık 500 e-postaya izin verir.

## Test

```bash
npm test
```

Testler gerçek e-posta göndermez ve Firestore'a bağlanmaz.
