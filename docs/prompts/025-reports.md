# P-025: Raporlar modülü

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman, Kod, Test |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Uygulanıyor |
| **Çıktı** | `docs/modules/08-reports.md`, rapor kodu, dizinleri ve testleri |

## Öğrenci isteği

> planı başlat ve bitene kadar devam et her bir adım bittiğinde commit atacaksın

## Referans dokümanlar

- `docs/07-implementation-plan.md` 6. modül, `docs/modules/08-reports.md`
- `docs/02`, `docs/04`, `docs/05`, `docs/06`

## Prompt

### Amaç ve kapsam

`docs/modules/08-reports.md` dokümanındaki rapor ekranını yaz.

### Veri modelleri ve koleksiyonlar

Yeni koleksiyon yoktur. `properties`, `appointments`, `offers`, `agents` ve `activity_logs` okunur.

### Ekranlar ve davranışlar

SCR-29 ve ana sayfadaki bağlantısı.

### İş kuralları

K67 – K70.

### Yetkilendirme

`report.view` ve `log.view` izinleri; sorgular kullanıcının kapsamını taşır.

### Hata yönetimi ve validasyon

Sayılar okunamazsa hata ve "Tekrar dene" gösterilir; eski dönemin sayısı yeni dönemin altında gösterilmez.

### Kodlama standartları

Katmanlar ve klasörler değişmez. Grafik için 03'te onaylanan `fl_chart` kullanılır; başka paket eklenmez.

### Beklenen test senaryoları

TS-88 – TS-90.

### Kabul kriterleri

- FR-RPT-01 – FR-RPT-05 karşılanır.
- Dizinler gerçek projede denenir.
- Analiz temiz, bütün testler ve GitHub'daki kural testleri geçer.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:**
- **İncelemede bulunan:**
- **Elle yapılan değişiklik:**
- **Test:**
