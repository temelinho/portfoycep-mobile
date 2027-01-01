# P-027: "Danışman" yerine "Emlakçı"

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman ve kod |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Uygulanıyor |
| **Çıktı** | `lib/`, `tool/mailer/`, `tool/seed/roles.json`, testler, `docs/` |

## Öğrenci isteği

> uygulamada danısan ne danısman ne kime danısıyor neden danısıyor ev sahibi var mı bu tur mantık hatası var mı su anda

> danısman yerine emlakcı yap o ismi

## Referans dokümanlar

- `docs/02-functional-requirements.md` (roller)
- `docs/05-ui-ux-guidelines.md` (metin kuralları)
- `docs/modules/02-office-invitations.md`

## Prompt

### Amaç ve kapsam

Kullanıcının gördüğü her yerde "Danışman" ve "Emlak danışmanı" yerine "Emlakçı" yaz: ekranlar, hata mesajları, davet e-postası. Güncel dokümanlar ve test adları da aynı kelimeyi kullansın.

Eski prompt kayıtları ve tasarım önerileri (`docs/prompts/`, `docs/design/`) o günün kaydıdır, değişmez.

### Veri modelleri ve koleksiyonlar

Değişmez. Rolün ve hesap türünün Firestore'daki değeri `agent`, koleksiyonun adı `agents` kalır; kayıtlı hesaplar etkilenmez.

### Ekranlar ve davranışlar

Yalnızca metin değişir.

### İş kuralları

- **K72** Ofiste çalışan kişinin adı uygulamada "Emlakçı"dır. Kelime herkes için açıktır; "danışman" kimin kime danıştığı sorusunu doğuruyordu.

### Yetkilendirme

Güvenlik kuralları değişmez.

### Hata yönetimi ve validasyon

Hata mesajlarındaki kelime de değişir.

### Diğer modüllerle ilişkiler

Bütün modüllerin metinleri etkilenir.

### Kodlama standartları

Düz bul-değiştir yapılmaz, Türkçe ekler yeni kelimeye uyar: danışmanı → emlakçıyı veya emlakçısı, danışmana → emlakçıya, danışmanın → emlakçının.

### Beklenen test senaryoları

Yeni senaryo yoktur. Testlerin beklediği metinler yeni kelimeye çevrilir, denetledikleri davranış aynı kalır.

### Kabul kriterleri

- `lib/` ve `tool/` içinde "danışman" kelimesi kalmaz.
- Uzayan veya kısalan metinler ekranda taşmaz.
- Bütün testler geçer.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:**
- **İncelemede bulunan:**
- **Elle yapılan değişiklik:**
- **Test:**
