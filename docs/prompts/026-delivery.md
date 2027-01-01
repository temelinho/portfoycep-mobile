# P-026: Teslim hazırlığı

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman, Kod, Test |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Uygulanıyor |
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

- **Üretilen:**
- **İncelemede bulunan:**
- **Elle yapılan değişiklik:**
- **Test:**
