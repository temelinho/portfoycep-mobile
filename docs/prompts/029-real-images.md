# P-029: Gerçekçi görseller ve yeni logo

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Tasarım |
| **Araç** | Claude Code (Claude Opus 5.6) ve Gemini (görsel üretimi) |
| **Durum** | Tamamlandı |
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

Yeni paket eklenmez. Logo, Gemini'nin seçilen çizimi ölçülerek kodda vektör olarak yeniden çizilir; böylece temanın renklerini alır. `assets/` içindeki görseller WebP, örnek fotoğraflar JPEG'dir. Dosya adları aynı kalır.

### Beklenen test senaryoları

Yeni ekran davranışı yoktur; bütün testler yeniden çalışır.

- **TS-94** (birim): demo ilanlarının adını verdiği her fotoğraf vardır, JPEG'dir ve boyut sınırına uyar.

### Kabul kriterleri

- Hiçbir ilanda çizim görsel kalmaz; fotoğraf ilanın türüne uyar.
- Logo 24 piksel boyutunda da tanınır.
- Uygulama 1 MB'tan fazla büyümez.

### Gemini'ye verilen promptlar

Hepsi aynı sohbette, sırayla gönderildi. Her görsel dört parçaya (sonuncusu iki) kesildi ve küçültüldü.

| Sıra | Görsel | Prompt |
|---|---|---|
| 1 | Apartman 1 – 4 | Generate one photorealistic image in 16:9: a seamless 2x2 grid of four separate real-estate listing photos, each cell exactly one quarter of the image, no borders, no gaps, no text, no logos, no people, no readable signs or licence plates. Natural daylight, shot on a full-frame camera with a 24mm lens, mid-range Turkish city architecture. Top left: modern 5-storey apartment building with white plaster and wood-look panels, balconies, small trees. Top right: new 7-storey apartment building at dusk, warm lit windows. Bottom left: older but well-kept 4-storey beige apartment building on a quiet street. Bottom right: gated residential complex with two apartment blocks, landscaped garden and playground. |
| 2 | Apartman 5 – 6, müstakil ev 1 – 2 | Same format and rules (one 16:9 image, seamless 2x2 grid, photorealistic, no borders, no text, no people). Top left: small modern 3-storey apartment building with large balconies, sunny day. Top right: 5-storey apartment building near a school street, warm beige and brown facade. Bottom left: single-storey detached house with red tile roof, front garden and low white fence. Bottom right: renovated two-storey detached stone house with grey roof and small garden. |
| 3 | Villa 1 – 3, arsa 1 | Same format and rules (one 16:9 image, seamless 2x2 grid, photorealistic, no borders, no text, no people). Top left: modern white two-storey villa with a swimming pool, sunny day. Top right: large luxury villa with pool on a hillside with mountain view at dusk. Bottom left: stone-clad two-storey villa with lush garden, no pool. Bottom right: empty flat building plot of bare land on a street corner with new villas in the background. |
| 4 | Dükkân 1 – 2, ofis, arsa 2 | Same format and rules (one 16:9 image, seamless 2x2 grid, photorealistic, no borders, no text, no people, blank shop signs). Top left: empty ground-floor retail shop with large glass windows on a busy city street. Top right: corner shop space in a new building, glass front, evening light. Bottom left: bright modern open-plan office interior with desks and glass partitions. Bottom right: wide flat rural field beside an asphalt road with mountains far away. |
| 5 | Salon 1 – 3, mutfak 1 | Same format and rules (one 16:9 image, seamless 2x2 grid, photorealistic, no borders, no text, no people), now interiors of Turkish family homes, tidy and bright. Top left: living room with a grey-blue sofa, parquet floor, balcony door. Top right: living room with a terracotta sofa and large windows. Bottom left: elegant living room with a dark sofa, fireplace and garden view. Bottom right: white modern fitted kitchen with a small dining table. |
| 6 | Mutfak 2, yatak odası 1 – 2 (banyo kullanılmadı) | Same format and rules (one 16:9 image, seamless 2x2 grid, photorealistic, no borders, no text, no people), interiors. Top left: sage green fitted kitchen with wooden countertop. Top right: main bedroom with a double bed, lilac bedding and bedside lamps. Bottom left: bedroom with a double bed, teal bedding and built-in wardrobe. Bottom right: modern bathroom with a walk-in shower and a mirror that shows no person. |
| 7 | Logo seçenekleri | Generate one 16:9 image: four different flat vector app-icon symbols for a real-estate office app called PortfoyCep (portfolio in your pocket), in a 2x2 grid on a pure white background, each symbol centred in its quarter with wide white margins. Symbols only, no text or letters, no shadows, no gradients, no 3D, no mockups. Exactly two colours: deep violet #7040CC and near-black #1E1B24. Idea: a house whose body is also a pocket or a folder. Very simple bold geometric shapes, readable at 24 pixels, premium and elegant. Top left: house outline with a pocket curve inside. Top right: map-pin and house combined. Bottom left: solid house with a doorway formed by a pocket. Bottom right: letter-free roof over a phone-shaped body. |
| 8 | Giriş kapağı, ofis kartı | Generate one 16:9 image: a seamless 2x1 layout, the image split into exactly two stacked halves, top half and bottom half, no border, no gap. Photorealistic architectural photography, no text, no logos, no people. Top half: a wide panoramic shot of an elegant modern two-storey villa with warm lit windows at golden hour, soft violet sky, garden and pool, house centred. Bottom half: a wide panoramic shot of an upscale real-estate office storefront on a city street at dusk, floor-to-ceiling glass, warm interior lighting, dark frame facade, blank sign, calm pavement. |

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|
| 1 | Son prompt yeniden gönderildi | Öğrenci çalışmayı durdurunca yanıt yarım kaldı | – |

## Sonuç ve inceleme

- **Üretilen:** 23 ev fotoğrafı ve küçük resimleri, giriş kapağı, ofis kartı, çatı ve cep telefonundan oluşan logo, Android ve web simgeleri; `demo.js` için `--photos` seçeneği.
- **İncelemede bulunan:** Ofis fotoğrafı akşam çekimi olduğu için eski karartma fazla geldi, azaltıldı. Logonun çizgileri küçük boyutta ince kaldı, kalınlaştırıldı. Hiçbir ilanın kullanmadığı `office_2` silindi.
- **Elle yapılan değişiklik:** Yok.
- **Test:**
