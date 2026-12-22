# P-006: Veritabanı tasarımı dokümanı

| | |
|---|---|
| **Tarih** | 2026-12-22 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/04-database-design.md`; uyum için `README.md`, `docs/01-project-overview.md`, `docs/02-functional-requirements.md` |

## Öğrenci isteği

> Onaylıyorum, 04'e geç

Aşağıdaki detaylı promptu yapay zekâ, bu istek ve referans dokümanlar üzerinden yazdı.

## Referans dokümanlar

- `docs/02-functional-requirements.md`: gereksinimler, durum geçişleri, iş kuralları, alan sınırları ve 15. bölümdeki kısıtlar
- `docs/03-technical-architecture.md`: Firestore kullanım kuralları (AR-16 – AR-26)
- `README.md`: planlanan 16 koleksiyon

## Prompt

### Amaç ve kapsam

PortföyCep için `docs/04-database-design.md` dosyasını yaz. Doküman, Cloud Firestore'daki bütün koleksiyonları, alanları ve ilişkileri tanımlar. Model sınıfları, repository'ler, Security Rules ve dizinler bu dokümandan üretilecektir.

### İçerik

1. Koleksiyon listesi; her birinin amacı, belge kimliği ve ilgili gereksinimler
2. İlişki diyagramı (Mermaid)
3. Her koleksiyonun alanları: ad, tip, zorunluluk, açıklama
4. Enum değerleri ve Türkçe karşılıkları
5. Tekrarlanan (denormalize) alanlar, nedeni ve ne zaman güncellendiği
6. Birden fazla belgeyi değiştiren işlemler ve bu işlemde yazılan belgeler
7. İş kurallarının veritabanı tasarımıyla nasıl garanti edildiği
8. Sorgular ve gereken dizinler
9. Silme davranışı, kota ve boyut hesabı, başlangıç verisi

### Çözülmesi gereken sorunlar

- Firestore alan bazında gizleme yapamaz: açık adres, mal sahibi ve müşteri iletişim bilgileri ayrı belgelerde tutulmalı (FR-PRP-11, FR-APT-07, FR-REQ-04).
- Security Rules sorgu çalıştıramaz: BR-04, BR-09, BR-10 ve BR-16 sayaç veya belge kimliğiyle garanti edilmeli. Edilemeyen kural açıkça yazılmalı.
- Security Rules bir istekte sınırlı sayıda belge okuyabilir: BR-12'deki toplu kapatma çok teklif olduğunda da çalışmalı.
- Müşteri, mal sahibinin hesabını bilmeden ona bildirim oluşturabilmeli.
- Fotoğraf ve küçük resim alanları gereksiz yere dizinlenmemeli.

### Kurallar

- Koleksiyon adları README ile uyumlu olsun; değişen veya eklenen varsa nedeni yazılsın.
- Her koleksiyon en az bir gereksinime dayansın; yalnızca sayıyı artırmak için koleksiyon eklenmesin.
- Riskli tasarım kararları Firestore emülatöründe denensin, sonucu bu dosyaya yazılsın.
- Yetki matrisi ve Security Rules'un tamamı yazılmasın (06 numaralı doküman).

### Kabul kriterleri

- En az 15 koleksiyon var ve hepsinin alanları tanımlı.
- `02` dokümanındaki her veri gereksiniminin bir karşılığı var.
- Diyagram, alan tabloları ve toplu işlemler birbiriyle çelişmiyor.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** `docs/04-database-design.md`: 17 ana ve 6 alt koleksiyon, ilişki diyagramı, toplu işlemler, dizinler, kota hesabı.
- **Diğer dokümanlarda değişen:** BR-04 kapanmış ilanları dışarıda bırakacak şekilde netleştirildi (K15), BR-10'a tek teklif kaydı eklendi (K13). README ve 01'deki koleksiyon sayısı güncellendi.
- **Öğrenci incelemesi:** "onayladım 05'e geç". K12–K15 kararları kabul edildi.
- **Test:** Taslak kurallarla Firestore emülatöründe 16 deneme yapıldı, son çalıştırmada hepsi geçti (aşağıda). Deneme kuralları geçiciydi, repoya eklenmedi; asıl kurallar modüllerle birlikte yazılacak.
- **Test sırasında bulunan:** İlk çalıştırmada 16 denemeden 3'ü kaldı. Biri 20 okuma sınırının uygulanmasını bekliyordu, emülatör ise bu sınırı uygulamıyor. Bu deneme teklifleri kapattığı için sonraki ikisi de düştü. Sınır denemesi çıkarıldı, yerine ikinci teklifin kabul edilememesi eklendi. Sınır Firebase dokümanından doğrulandı ve gerçek projede denenmek üzere 04'ün 7. bölümüne yazıldı.

| Denenen | İlgili |
|---|---|
| Müşteri kendi rolünü değiştiremez | AC-02 |
| Mal sahibi yalnızca kendi mülklerini ve tekliflerini sorgular (3 deneme) | FR-PRP-08, FR-OFR-06 |
| Müşteri yayında olmayan ilanı ve fotoğraflarını göremez (3 deneme) | FR-SRC-01 |
| Beşinci talep açılır, altıncı açılmaz | BR-16 |
| Randevu saati: tam saat, 09.00–18.00, en az 2 saat sonrası | BR-07, BR-08 |
| Saat kilidi olmadan onay verilemez | BR-09 |
| Aynı saate eş zamanlı iki onaydan yalnızca biri geçer | BR-09, AC-06 |
| İlan, danışman sayacı artırılmadan eklenemez | BR-04 |
| İlan kapanmadan teklif kabul edilemez, kapandıktan sonra ikincisi kabul edilemez (2 deneme) | BR-12 |
| 39 açık teklif varken ilan tek işlemde kapanır | BR-12 |
| Kapanan ilana yeni teklif verilemez | BR-06 |
