# Başlangıç verisi

Uygulamanın yazamadığı hazır verileri Firestore'a yükler (AU-05, K31).

| Dosya | İçerik | Kaynak |
|---|---|---|
| `roles.json` | 4 rol ve izinleri | `docs/06-authentication-authorization.md`, 3. bölüm |
| `locations.json` | 81 il ve 973 ilçe | [Türkiye'nin ilçeleri](https://tr.wikipedia.org/w/index.php?oldid=38784656) (Vikipedi, CC BY-SA 4.0), 2026-12-31 |
| `property_features.json` | 20 ilan özelliği | Proje için yazıldı |

İlçe listesinde yalnızca il ve ilçe adları alındı. Büyükşehir olmayan illerde il merkezi "Merkez" adıyla, "Karadeniz Ereğli" resmî adıyla "Ereğli" olarak yazıldı.

## Çalıştırma

```bash
npm ci
node seed.js
```

Bu komut yerel emülatöre yazar. Betik tekrar çalıştırılabilir: aynı belgeleri yeniler, listede olmayanları silmez. Tek koleksiyon için `--only property_features` eklenir.

## Demo verisi

`demo.js`, verilen ofise uydurma kişiler ekler: 7 danışman, 5 mal sahibi ve her durumdan 17 davet. Ofisin önce uygulamadan kurulmuş olması gerekir.

```bash
node demo.js --office <ofis kimliği>
node demo.js --office <ofis kimliği> --remove
```

- Bütün kimlikler `demo-` ile başlar; `--remove` yalnızca bu betiğin yazdığı belgeleri siler.
- E-postalar `example.com` adresidir, telefonlar `0500 000 00 01` gibi gerçek olmayan numaralardır.
- Bu kişilerin Authentication hesabı yoktur, onlarla giriş yapılamaz.

## Gerçek proje

1. Firebase Console → Proje ayarları → Hizmet hesapları → "Yeni özel anahtar oluştur" ile anahtarı indirin.
2. Dosyayı **repo dışında** bir klasöre koyun. Anahtar bütün güvenlik kurallarını atlar; kimseyle paylaşılmaz, repoya girmez (AR-28).
3. PowerShell'de anahtarın yolunu verip betiği çalıştırın:

```powershell
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\guvenli-klasor\anahtar.json"
node seed.js --project portfoycep
node demo.js --project portfoycep --office <ofis kimliği>
```

4. İş bitince anahtarı Google Cloud Console'dan silin; yeniden gerekirse yenisi oluşturulur.
