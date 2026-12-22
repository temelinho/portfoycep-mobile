# P-004: Fonksiyonel gereksinimler dokümanı

| | |
|---|---|
| **Tarih** | 2026-12-22 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/02-functional-requirements.md` |

## Öğrenci isteği

> 02ye başla, prompt saklama ve commit push adımlarını unutma

Aşağıdaki detaylı promptu yapay zekâ, bu istek ve referans dokümanlar üzerinden yazdı.

## Referans dokümanlar

- `docs/01-project-overview.md`: roller, modüller, iş akışı, kapsam dışı konular, K1–K4 kararları
- `README.md`: planlanan koleksiyonlar ve ekranlar
- Dönem projesi duyurusu, 2. bölüm (proje gereksinimleri)

## Prompt

### Amaç ve kapsam

PortföyCep için `docs/02-functional-requirements.md` dosyasını yaz. Doküman, uygulamanın **ne yapacağını** tanımlar; nasıl yapılacağı 03–06 numaralı dokümanlara bırakılır. Modül dokümanları, kod promptları ve testler buradaki gereksinim numaralarına atıf yapacaktır.

### İçerik

1. Gereksinimler, `01` dokümanındaki sekiz modüle göre gruplanır.
2. Her gereksinimin değişmeyen bir numarası (`FR-AUTH-01` gibi), ilgili rolü ve önceliği (Zorunlu / İsteğe bağlı) olur.
3. İlan, randevu, teklif ve müşteri talebi için durumlar, geçişler ve geçişi yapabilen rol yazılır.
4. İş kuralları ayrı numaralanır (`BR-01`).
5. Alan doğrulama kuralları sayısal sınırlarla verilir.
6. Fonksiyonel olmayan gereksinimler (güvenlik, performans, kullanılabilirlik) yazılır.
7. Kabul senaryoları başarılı akışların yanında yetkisiz erişim denemelerini de kapsar.

### Uyulacak kararlar

- K1: Birden fazla ofis vardır, danışman tek ofise bağlıdır.
- K2: Herkes müşteri olarak kaydolur; danışman ve mal sahibi rolünü ofis sahibi verir.
- K3: Ofisi oluşturan kişi o ofisin sahibi olur.
- K4: Yalnızca ücretsiz hizmetler kullanılır. Sunucu kodu yoktur, bu yüzden her iş kuralı istemcide ve Firestore Security Rules ile uygulanabilir olmalıdır.
- Mal sahibi yalnızca görüntüler; teklif kabul veya reddetmez.

### Kurallar

- Gereksinimler test edilebilir yazılsın; "hızlı", "kolay" gibi ölçülemeyen ifadeler kullanılmasın.
- Firestore bir belgeyi alan bazında gizleyemez. Bir rolün görmemesi gereken bilgi varsa bu, 04 numaralı doküman için kısıt olarak belirtilsin.
- `01` dokümanında olmayan yeni kararlar gizlenmesin, onaya sunulmak üzere ayrı bölümde listelensin.
- Tam yetki matrisi, koleksiyon alanları ve ekran tasarımı yazılmasın.

### Kabul kriterleri

- Sekiz modülün ve dört rolün hepsi için gereksinim var.
- Gereksinim ve kural numaraları tekrar etmiyor.
- Durum geçişleri iş kurallarıyla çelişmiyor.
- Kapsam dışı konulara gereksinim yazılmamış.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** `docs/02-functional-requirements.md`: fonksiyonel gereksinimler, durum geçişleri, iş kuralları, alan doğrulama ve kabul senaryoları.
- **İncelemede bulunan (yapay zekânın kendi kontrolü):** İlk taslakta ofis sahibinin ilanı kapatması ile teklif ve randevu geçişleri çelişiyordu; pasif ilandaki teklifin kabulü tanımsızdı. İkisi de düzeltildi, BR-18 ve BR-19 eklendi.
- **Bilinen sınır:** Promptta her iş kuralının Security Rules ile uygulanabilir olması istenmişti. Kurallar sorgu çalıştıramadığı için BR-04, BR-16 ve BR-18 ek tasarım gerektiriyor; bu, dokümanın 15. bölümüne yazıldı.
- **Öğrenci incelemesi:** "Onaylıyorum, 03'e geç". K5–K8 kararları kabul edildi.
- **Test:** Numara tekrarı ve tanımsız atıf betikle kontrol edildi, sorun çıkmadı.
