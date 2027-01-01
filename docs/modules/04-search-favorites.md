# Modül 04 – Arama ve favoriler

| | |
|---|---|
| **Durum** | Onaylandı (plan onayı, K43) |
| **Prompt** | [P-021](../prompts/021-search-favorites.md) |
| **Aşama** | 6 ([yol haritası](../00-roadmap.md)) |
| **Dayandığı dokümanlar** | [02](../02-functional-requirements.md) 3. bölüm, [04](../04-database-design.md) 9. bölüm, [05](../05-ui-ux-guidelines.md) SCR-06, 07, 10 |

Giriş yapan herkes bütün ofislerin yayındaki ilanlarını listeler, filtreler ve ilan numarasıyla açar. Müşteri beğendiği ilanı favorilerine ekler.

## 1. Gereksinimler

| Gereksinim | Nerede karşılanır |
|---|---|
| FR-SRC-01 Yayındaki ilanlar | SCR-06 |
| FR-SRC-02 Filtreler | SCR-06, filtre paneli |
| FR-SRC-03 Sıralama | SCR-06, filtre paneli |
| FR-SRC-04 20'şerlik sayfalar | SCR-06 |
| FR-SRC-05 İlan numarası | SCR-06, numara alanı |
| FR-SRC-07 Favoriler | SCR-07 kalp düğmesi, SCR-10 |

FR-SRC-06 (özellik filtresi) isteğe bağlıdır ve bugünkü planın dışındadır.

## 2. Kararlar

| No | Karar | Gerekçe |
|---|---|---|
| K48 | Türe, yere, odaya göre eşitlik filtreleri ve sıralama sunucuda; fiyat aralığı fiyat sıralamasında sunucuda, "en yeni" sıralamasında ve en küçük alan her zaman uygulamada uygulanır. Uygulama 20 uygun ilan bulana veya liste bitene kadar sonraki sayfayı okur | Her filtre birleşimi için ayrı dizin gerekmez; sonuç her durumda doğrudur |
| K49 | Kalp düğmesi ilan ayrıntısındadır, listede yoktur | Her liste açılışında bütün favorileri okumak gerekmez |
| K50 | Arama, müşteride alt menüdedir. Diğer roller ana sayfanın üst çubuğundaki arama simgesiyle açar; menüde "Ana sayfa" seçili kalır | `05` 3. bölüm |

## 3. Ekranlar

| Ekran | Rol | İçerik |
|---|---|---|
| SCR-06 İlan arama | Herkes | İlan numarası alanı, filtre düğmesi (etkin filtre sayısıyla), ilan listesi |
| Filtre paneli | Herkes | İşlem türü, mülk türü, il, ilçe, fiyat aralığı, oda sayısı, en küçük alan, sıralama; "Uygula" ve "Temizle" |
| SCR-10 Favoriler | MÜ | Favoriye eklenme sırasıyla ilanlar; yayından kalkan ilan başlığıyla ve "İlan yayında değil" notuyla durur, listeden çıkarılabilir |
| SCR-07 | MÜ | Üst çubukta kalp düğmesi |
| SCR-05 | MÜ, MS | "Son eklenen ilanlar": en yeni 5 ilan ve "Tümü" |

İlan numarası 8 hanelidir. Numara yayında değilse ayrıntı sayfası "Bu ilan yayında değil veya bulunamadı." yazar; ilanın var olup olmadığını söylemez.

En büyük fiyat en küçük fiyattan küçük olamaz.

## 4. Veri ve yetki

| İşlem | Kural |
|---|---|
| İlan listeleme | Sorgu `status == published` içermek zorundadır |
| Favori ekleme | `favorite.manage` izni olan kullanıcı, kendi adına, yayındaki ilana; kimlik `{uid}_{ilan no}`, başlık ilanınkiyle aynı |
| Favori okuma, silme | Yalnızca sahibi |
| Favori değiştirme | Yok |

Dizinler: `status` + (yok, `transactionType`, `propertyType`, `cityId`, `districtId`, `roomLayout`) × (`publishedAt` ↓, `price` ↑, `price` ↓) ve `favorites`: `userId`, `createdAt` ↓. İlçe seçilince il sorguya eklenmez, ilçe kimliği ili içerir.

Rolü değişen kullanıcının favorileri silinmez, ekranı kapanır.

## 5. Testler

| No | Senaryo | Tür |
|---|---|---|
| TS-57 | Yayındaki ilanlar listelenir, durum filtresiz sorgu reddedilir | Kural |
| TS-58 | Favori: başkası adına, yayında olmayan ilana, hatalı başlıkla veya müşteri olmayan kullanıcıyla reddedilir; yalnızca sahibi okur ve siler | Kural |
| TS-59 | Filtre, sıralama ve sayfalama; uygulamada elenen ilanların yerine yenisi okunur | Dart |
| TS-60 | Filtre paneli, temizleme, ilan numarası | Ekran |
| TS-61 | Favoriye ekleme, çıkarma, yayından kalkan favori | Ekran |
