# P-026: Teslim hazırlığı

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman, Kod, Test |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tamamlandı; gerçek hesap ve Android denemesi bekliyor |
| **Çıktı** | `tool/seed/demo*.js`, kabul kontrolü, README ve APK |

## Öğrenci isteği

> planı başlat ve bitene kadar devam et her bir adım bittiğinde commit atacaksın

## Referans dokümanlar

- `docs/07-implementation-plan.md` 7. modül, `docs/07-implementation-plan.md`
- `docs/02`, `docs/04`, `docs/05`, `docs/06`

## Prompt

### Amaç ve kapsam

`docs/07-implementation-plan.md` 7. modülü uygula: sunum için örnek kayıtlar, AC-01 – AC-12 kontrolü, release APK, README, yol haritası ve prompt kayıtlarının son hâli.

### Veri modelleri ve koleksiyonlar

Örnek kayıtlar `docs/04` alanlarıyla aynı biçimdedir. Kimlikler `demo-`, ilan numaraları `900000` ile başlar (K71).

### Ekranlar ve davranışlar

Yeni ekran yoktur.

### İş kuralları

- **K71** Betik var olan belgeye dokunmaz, yalnızca eksikleri yazar. Bir demo numarası gerçek bir ilana aitse hiçbir şey yazmadan durur. `--remove` yalnızca demo kayıtlarını siler.
- Görseller proje için çizilir; internetten fotoğraf alınmaz.

### Yetkilendirme

Betik servis hesabıyla yazar; anahtar repoya girmez (AR-28). Güvenlik kuralları değişmez.

### Hata yönetimi ve validasyon

Ofis yoksa veya demo danışmanı ofiste etkin değilse betik yazmadan durur.

### Kodlama standartları

Katmanlar ve klasörler değişmez. Yeni paket eklenmez.

### Beklenen test senaryoları

Yeni uygulama davranışı yoktur. Örnek belgeler uygulamanın modelleriyle okunarak denenir; bütün testler yeniden çalışır.

### Kabul kriterleri

- Gerçek projedeki ofis örnek kayıtlarla dolu görünür.
- AC-01 – AC-12'nin her biri için kanıt yazılır; denenmeyen açıkça belirtilir.
- Release APK üretilir, README ve yol haritası koddaki duruma uyar.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** `tool/seed/demo_portfolio.js` ve 24 çizim; `docs/08-acceptance-check.md`; README'nin yeni dosya ağacı, kurulum ve durum bölümleri; release APK.
- **Gerçek proje:** Rapor dizinleri CI'dan geçen `1349990` commit'inden gönderildi. `demo.js` öğrencinin ofisine 201 belge ekledi, var olan 38 belgeye dokunmadı. Danışman sayaçları, fotoğraf sayıları, saat kilitleri ve kabul edilen teklifler geri okunup denetlendi; tutarsızlık yok. Uygulamanın 72 sorgusunun hepsi yeni dizinlerle cevap verdi.
- **APK:** 59,8 MB, Android 7.0 ve üstü, deneme anahtarıyla imzalı. Telefonda denenmedi.
- **İncelemede bulunan:** README'deki modül dosya adları repodakilerle aynı değildi; kurulumda gereksiz `flutterfire configure` adımı vardı. İkisi de düzeltildi.
- **Elle yapılan değişiklik:** Yok.
- **Test:** 539 uygulama testi ve kural testleri geçti. Örnek belgeler, geçici bir testle uygulamanın kendi modellerinden okundu. `--remove` komutu gerçek projede çalıştırılmadı.
- **Denenmeyen:** [`08`](../08-acceptance-check.md), 2. bölüm.
