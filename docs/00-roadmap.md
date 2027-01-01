# 00 – Yol Haritası

| | |
|---|---|
| **Son güncelleme** | 2027-01-01 |
| **Prompt** | [P-007](prompts/007-roadmap.md) |

Modüller tek tek, uçtan uca bitirilir: her modül veri modeli, güvenlik kuralı, ekran ve testiyle birlikte tamamlanır. Bu dosya her aşama bitince güncellenir.

Kalan aşamaların günlük planı: [`07`](07-implementation-plan.md)

## Aşamalar

| Aşama | Kapsam | Bitti sayılması için | Durum |
|---|---|---|---|
| 1. Analiz | `01` genel bakış, `02` gereksinimler | Her rolün ne yapabildiği yazılı | Bitti |
| 2. Tasarım | `03` mimari, `04` veritabanı, `05` ekranlar, `06` yetkiler | Koleksiyonlar, ekranlar ve yetki matrisi onaylı | Bitti |
| 3. Kurulum | Flutter projesi, Firebase bağlantısı, tema, yönlendirme, CI | Boş uygulama telefonda açılıyor ve Firebase'e bağlanıyor | Sürüyor |
| 4A. [Hesap ve oturum](modules/01-account-session.md) | Kayıt, giriş, çıkış, e-posta doğrulama, profil | Kullanıcı kaydolup giriyor, oturumu korunuyor | Sürüyor |
| 4B. [Ofis ve davetler](modules/02-office-invitations.md) | Roller ve izinler, ofis kurma, davetler | Her rol kendi ana sayfasını görüyor | Sürüyor |
| 5. [Portföy](modules/03-portfolio.md) | İlan ekleme, düzenleme, fotoğraf, ayrıntı | Danışman ilan giriyor, müşteri görüyor | Denenecek |
| 6. Arama ve favoriler | Filtreleme, sayfalama, favoriler | Müşteri aradığı ilanı buluyor | Sürüyor |
| 7. Randevular ve bildirimler | Talep, onay, iptal, çakışma kontrolü, bildirim ekranı | Randevu iki tarafta da görünüyor, karşı taraf bildirim alıyor | Bekliyor |
| 8. Teklifler | Teklif, karşı teklif, kabul, ret | Kabul edilince ilanın durumu değişiyor | Bekliyor |
| 9. Müşteriler ve talepler | Müşteri defteri, müşteri talebi, eşleştirme | Uygun ilan çıkınca müşteri haber alıyor | Bekliyor |
| 10. Raporlar | Ofis ve danışman istatistikleri | Ofis sahibi gerçek verileri görüyor | Bekliyor |
| 11. Teslim | Genel test, demo verisi, APK, README | Temiz kurulumda sorunsuz çalışıyor | Bekliyor |

Güvenlik kuralları ve testler sona bırakılmaz, 4. aşamadan itibaren her modülle birlikte yazılır.

## Her modülde izlenen döngü

1. **Gereksinim:** `docs/modules/` altında modül dokümanı
2. **Prompt:** `docs/prompts/` altında numaralı prompt ve onayı
3. **Kod:** model → güvenlik kuralı → repository → provider → ekran
4. **Kontrol:** `flutter analyze`, testler ve cihazda deneme
5. **Kayıt:** sonucun prompt dosyasına yazılması, commit ve push

## Açık riskler

| Risk | Ne zaman ele alınacak |
|---|---|
| Security Rules'un 20 belge okuma sınırı emülatörde denenemiyor; çok teklifli ilanın kapatılması gerçek projede denenmeli (`04`, 7. bölüm) | 8. aşama |
| En küçük alan filtresinin dizini gerçek projede kesinleşecek (`04`, 9. bölüm) | 6. aşama |
| `flutter_image_compress` ileriki Flutter sürümlerinde derlenmeyebilir (`03`, 2. bölüm) | Flutter yükseltilirse |
| Çıkışta Firestore önbelleğinin silinmesi cihazda denenmeli (`06`, 1. bölüm) | 4. aşama |
| Denemeler Chrome'da yapılıyor (K22); her modül teslimden önce Android'de de denenmeli | Her modül |
| Doğrulama e-postası öğrencinin kutusuna ulaşmadı; davet kabulü doğrulanmış e-posta istiyor (BR-03) | 4B kabul denemesinden önce |
| Sanal cihazda debug açılışı 26 saniye sürdü; release derlemesinde ölçülmeli | 4. aşama |
