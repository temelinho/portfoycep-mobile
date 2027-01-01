# P-021: Arama ve favoriler modülü

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman, Kod, Test |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tamamlandı |
| **Çıktı** | `docs/modules/04-search-favorites.md`, arama ve favori kodu, kuralları ve testleri |

## Öğrenci isteği

> planı başlat ve bitene kadar devam et her bir adım bittiğinde commit atacaksın

## Referans dokümanlar

- `docs/07-implementation-plan.md` 2. modül, `docs/modules/04-search-favorites.md`
- `docs/02`, `docs/04`, `docs/05`, `docs/06`

## Prompt

### Amaç ve kapsam

`docs/modules/04-search-favorites.md` dokümanındaki modülü iki adımda yaz: önce arama, sonra favoriler ve ana sayfadaki son ilanlar.

### Veri modelleri ve koleksiyonlar

`favorites` koleksiyonu; `properties` için arama dizinleri. Filtre, Firestore'u bilmeyen bir modeldir.

### Ekranlar ve davranışlar

SCR-06, SCR-10, SCR-07'de kalp düğmesi, SCR-05'te son ilanlar. Liste, kart ve durum bileşenleri portföyden gelir.

### İş kuralları

K48 – K50.

### Yetkilendirme

Modül dokümanı 4. bölüm.

### Hata yönetimi ve validasyon

Yayında olmayan ve bulunmayan ilan aynı mesajı alır. Favoriler okunurken kapanmış ilan listeyi bozmaz.

### Kodlama standartları

Katmanlar ve klasörler değişmez. Yeni paket eklenmez.

### Beklenen test senaryoları

TS-57 – TS-61.

### Kabul kriterleri

- Her filtre tek başına ve birlikte doğru sonuç verir.
- Dizinler gerçek projede denenir.
- Analiz temiz, bütün testler ve GitHub'daki kural testleri geçer.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** SCR-06 ve SCR-10, süzme sayfası, ilan numarasıyla arama, ayrıntıda kalp düğmesi, ana sayfada son eklenen ilanlar; favori kuralları ve arama dizinleri.
- **İncelemede bulunan:** Yok.
- **Elle yapılan değişiklik:** Yok.
- **Test:** TS-57 ve TS-58 GitHub Actions'ta, TS-59 – TS-61 yerelde geçti. 33 filtre ve sıralama birleşimi gerçek projede hatasız çalıştı. Gerçek hesapla denenmedi.
