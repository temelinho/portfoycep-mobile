# P-008: UI/UX dokümanı

| | |
|---|---|
| **Tarih** | 2026-12-22 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Taslak |
| **Çıktı** | `docs/05-ui-ux-guidelines.md` |

## Öğrenci isteği

> onayladım 05'e geç fakat 05ten sonra sistemin durumuna göz atacağız

Aşağıdaki detaylı promptu yapay zekâ, bu istek ve referans dokümanlar üzerinden yazdı.

## Referans dokümanlar

- `docs/02-functional-requirements.md`: gereksinimler, durum geçişleri, NFR-02, NFR-03, NFR-06 – NFR-08
- `docs/03-technical-architecture.md`: AR-07, AR-08 (ekran durumları), AR-11 – AR-13 (yönlendirme), AR-38 (tema)
- `docs/04-database-design.md`: alanlar ve enum karşılıkları
- `README.md`: planlanan 18 ekran

## Prompt

### Amaç ve kapsam

PortföyCep için `docs/05-ui-ux-guidelines.md` dosyasını yaz. Doküman, ekranları, menüleri, kullanıcı akışlarını ve görsel kuralları tanımlar. Ekran kodları bu dokümandan üretilecektir.

### İçerik

1. Ekran listesi: numara, rota, izinli roller, karşıladığı gereksinimler
2. Her rolün alt menüsü ve ekranlar arası geçişler
3. Rol bazında ana sayfa içeriği
4. Önemli ekranların yerleşimi ve duruma göre gösterilen işlemler
5. Yükleniyor, boş ve hata durumlarının metinleri
6. Renk, yazı, boşluk ve ortak bileşenler
7. Farklı ekran genişliklerinde davranış
8. Form, onay penceresi ve metin kuralları
9. Uçtan uca kullanıcı akışları

### Kurallar

- Bir ekran, yalnızca `02` dokümanındaki bir gereksinimi karşılıyorsa eklenir.
- Ekranda gösterilen işlem, `02`'nin 9. bölümündeki durum geçişleriyle ve yapabilen rolle aynı olmalı.
- Kısa işlemler ayrı ekran yerine alt panel veya pencere olur; bunlar ekran sayısına katılmaz.
- Renk çiftleri WCAG AA (en az 4,5:1) kontrastını sağlamalı ve hesaplanarak doğrulanmalı.
- Durum yalnızca renkle anlatılmamalı.
- Yetki matrisinin tamamı yazılmasın (06 numaralı doküman).

### Kabul kriterleri

- En az 15 ekran var, README'deki 18 ekranın hepsinin karşılığı var.
- Arayüzü olan her gereksinim en az bir ekrana bağlı.
- Dört rolün hepsi için menü ve ana sayfa tanımlı.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** Henüz üretilmedi.
- **İncelemede bulunan:** -
- **Test:** -
