# P-029: Gerçekçi görseller ve yeni logo

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Tasarım |
| **Araç** | Claude Code (Claude Opus 5.6) ve Gemini (görsel üretimi) |
| **Durum** | Uygulanıyor |
| **Çıktı** | `tool/seed/demo_photos/`, `assets/images/`, logo ve uygulama simgeleri |

## Öğrenci isteği

> gercek gorseller kullan projede geminiye baglan chromeden suni evler için fotolar üret uygulamamız için de logo vs uret emlak ofisi için de şık dursun projemiz

## Referans dokümanlar

- `docs/05-ui-ux-guidelines.md` (renkler, K38 – K42)
- `tool/seed/README.md` (örnek veri)

## Prompt

### Amaç ve kapsam

Çizim görsellerin yerine gerçek fotoğraf gibi görünen görseller koy: örnek ilanların fotoğrafları, giriş ekranının kapağı ve ofis kartı. Uygulamaya yeni bir logo hazırla; açılış ekranı, üst çubuk, Android ve web simgeleri aynı logoyu kullansın.

### Veri modelleri ve koleksiyonlar

Değişmez. Fotoğraflar yine `property_images` belgelerinde, en fazla 200 KB; kapak küçük resmi en fazla 20 KB.

### Ekranlar ve davranışlar

Ekranların düzeni değişmez, yalnızca görseller değişir. Fotoğrafın üstündeki yazı açık ve koyu temada okunur kalır.

### İş kuralları

- **K74** Örnek ilanların fotoğrafları, kapaklar ve logo Gemini ile üretilir; var olmayan evleri gösterir. Görsellerde gerçek marka, tabela yazısı, plaka veya yüz bulunmaz. K41'in çizimlerle ilgili kısmının yerini alır.

### Yetkilendirme

Değişmez.

### Hata yönetimi ve validasyon

Değişmez.

### Kodlama standartları

Yeni paket eklenmez. `assets/` içindeki görseller WebP, örnek fotoğraflar JPEG'dir. Dosya adları aynı kalır.

### Beklenen test senaryoları

Yeni davranış yoktur; bütün testler yeniden çalışır. Örnek fotoğrafların boyut sınırı denetlenir.

### Kabul kriterleri

- Hiçbir ilanda çizim görsel kalmaz; fotoğraf ilanın türüne uyar.
- Logo 24 piksel boyutunda da tanınır.
- Uygulama 1 MB'tan fazla büyümez.

### Gemini'ye verilen promptlar

Kullanıldıkça aşağıdaki tabloya olduğu gibi yazılır.

| Sıra | Görsel | Prompt |
|---|---|---|

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:**
- **İncelemede bulunan:**
- **Elle yapılan değişiklik:**
- **Test:**
