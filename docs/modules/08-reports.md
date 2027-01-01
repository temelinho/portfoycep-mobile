# Modül 08 – Raporlar

| | |
|---|---|
| **Durum** | Onaylandı (plan onayı, K43) |
| **Prompt** | [P-025](../prompts/025-reports.md) |
| **Aşama** | 10 ([yol haritası](../00-roadmap.md)) |
| **Dayandığı dokümanlar** | [02](../02-functional-requirements.md) 8. bölüm, [03](../03-technical-architecture.md) AR-18, [05](../05-ui-ux-guidelines.md) SCR-29, [06](../06-authentication-authorization.md) |

Ofis yöneticisi ofisin, danışman kendi işinin sayılarını tek ekranda görür.

## 1. Gereksinimler

| Gereksinim | Nerede karşılanır |
|---|---|
| FR-RPT-01 Duruma göre ilan sayısı | Grafik |
| FR-RPT-02 Danışman karşılaştırması | Tablo, yalnızca OS |
| FR-RPT-03 Danışmanın kendi sayıları | Aynı ekran, kendi kapsamıyla |
| FR-RPT-04 Dönem seçimi | Bu ay, Son 3 ay, Bu yıl |
| FR-RPT-05 Son işlemler | Ekranın altında son 20 kayıt, yalnızca OS |

## 2. Kararlar

| No | Karar | Gerekçe |
|---|---|---|
| K67 | "Açık ilan" dönemden bağımsızdır: şu an taslak, yayında veya pasif olan ilanlar. Diğer üç sayı döneme göredir | Geçmişteki bir günün ilan sayısı saklanmaz, uydurulmaz |
| K68 | Dönemler Türkiye saatine göre ayın ilk gününde başlar. Son 3 ay, bu ay ve önceki iki aydır | Ay başındaki kayıtlar yanlış aya düşmez |
| K69 | Dönem sayıları: tamamlanan randevuda görüşme saati, teklifte ilk verildiği an, sonuçlanan işlemde ilanın kapandığı an. Yeniden açılan ilan sonuçlanmış sayılmaz | Her kayıt bir kez ve tek döneme sayılır |
| K70 | Karşılaştırmada yalnızca ofisteki etkin danışmanlar vardır; ofis toplamında ayrılanların eski işleri de bulunur | Ayrılan danışmanın kartı başka ofise geçmiş olabilir |

## 3. Ekran

SCR-29 yukarıdan aşağıya: dönem seçimi, dört sayı kartı, duruma göre ilan grafiği, danışman tablosu (OS), son işlemler (OS). Grafikteki her değer sayıyla da yazılır. Ana sayfadaki "Kayıtlar" bölümünden açılır.

## 4. Veri ve yetki

- Sayılar `count()` ile sunucuda alınır, kayıtlar indirilmez (AR-18). Yeni koleksiyon ve yeni kural yoktur; mevcut okuma kuralları yeterlidir.
- Danışman sorgusunda `officeId` ve `agentId`, yöneticide `officeId` bulunur; bunlar olmadan kurallar sorguyu reddeder.
- Yeni dizinler: ilanda `closedAt`, teklifte `createdAt` için ofis ve danışman kapsamı.

## 5. Testler

| No | Senaryo | Tür |
|---|---|---|
| TS-88 | Rapor sorguları: danışman kendi kapsamını, yönetici ofisini sayar; başka ofis ve daha geniş kapsam reddedilir (AC-11) | Kural |
| TS-89 | Dönem başlangıçları, dönem dışı ve başka danışmanın kayıtları sayılmaz | Dart |
| TS-90 | Yönetici ve danışman görünümü, dönem değişimi, hata ve yeniden deneme | Ekran |
