# P-005: Teknik mimari dokümanı

| | |
|---|---|
| **Tarih** | 2026-12-22 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/03-technical-architecture.md` |

## Öğrenci isteği

> Onaylıyorum, 03'e geç

Aşağıdaki detaylı promptu yapay zekâ, bu istek ve referans dokümanlar üzerinden yazdı.

## Referans dokümanlar

- `docs/01-project-overview.md`: K4 (yalnızca ücretsiz hizmetler)
- `docs/02-functional-requirements.md`: gereksinimler, iş kuralları, NFR-01 – NFR-09
- `README.md`: `lib/` klasör yapısı
- `CONTRIBUTING.md`: geliştirme sırası ve commit kuralları

## Prompt

### Amaç ve kapsam

PortföyCep için `docs/03-technical-architecture.md` dosyasını yaz. Doküman, bundan sonraki bütün kod promptlarının uyacağı teknik kuralları tanımlar. Aynı doküman verildiğinde farklı modüllerin aynı yapıda üretilmesi amaçlanır.

### İçerik

1. Teknoloji ve paketler, sürümleri ve seçilme nedenleri
2. Katmanlar, her katmanın sorumluluğu ve izin verilen bağımlılıklar
3. Klasör yapısı ve dosya adlandırma
4. Durum yönetimi: ekran durumlarının (yükleniyor, veri, boş, hata) ortak gösterimi
5. Yönlendirme ve role göre ekran engelleme
6. Hata yönetimi: Firebase hatalarının Türkçe mesaja çevrilmesi
7. Firestore kullanım kuralları: sayfalama, toplu yazma, transaction, çevrimdışı davranış, fotoğraf saklama
8. Güvenlik kuralları ve gizli bilgiler
9. Test stratejisi ve araçları
10. Ortam: Firebase projesi, emülatör, geliştirme makinesi gereksinimleri
11. Kodlama standartları

### Uyulacak kararlar

- Durum yönetimi Provider, yönlendirme go_router ile yapılır.
- Bağımlılık yönü: Ekran → Provider → Repository → Firebase. Ekranlar Firestore'a doğrudan erişmez. `services/`, Firestore dışındaki kaynakları (Authentication, cihaz) sarar.
- Cloud Storage, Cloud Functions ve Cloud Messaging kullanılmaz (K4).
- Hedef platform Android'dir.
- README'deki `lib/` klasörleri korunur.

### Kurallar

- Paket sürümleri tahmin edilmesin; kurulu Flutter sürümüyle birlikte çözümlenip derlendiği denenerek yazılsın.
- Her önemli karar için gerekçe ve vazgeçilen seçenek yazılsın.
- Koleksiyon alanları, ekran listesi ve yetki matrisi yazılmasın (04, 05 ve 06).
- Örnek kod yalnızca bir kuralı göstermek için ve kısa olsun.

### Kabul kriterleri

- NFR-01 – NFR-09 gereksinimlerinin her biri için teknik karşılık var.
- Katmanlar arası bağımlılık kuralı açık ve kodda denetlenebilir.
- Paketler kurulu Flutter sürümünde birlikte derleniyor.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** `docs/03-technical-architecture.md`: paketler, katmanlar, 40 numaralı mimari kural (AR-01 – AR-40), ortamlar ve test stratejisi.
- **Denemede bulunan:** `fake_cloud_firestore`, `limit` `startAfterDocument`'tan önce yazılınca sayfalama testinde başarısız oldu; sıra AR-16 kuralına yazıldı.
- **Açık nokta:** BR-12'de sorgu ile transaction arasında gelen yeni teklif açık kalabilir. Çözüm 04 numaralı dokümana bırakıldı.
- **Öğrenci incelemesi:** "Onaylıyorum, 04'e geç". K9–K11 kararları kabul edildi.
- **Test:** Paketler geçici bir projede Flutter 3.47.5 ile çözümlendi. Sayfalama, `count()` ve transaction denemesi sahte Firestore ile geçti. Uygulama paketleriyle Android debug APK derlemesi başarılı oldu (`flutter_localizations` bu derlemede yoktu, yalnızca paket çözümlemesi denendi). Derleme, `flutter_image_compress` için bir uyumluluk uyarısı verdi; uyarı 03'ün 2. bölümüne yazıldı.
