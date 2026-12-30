# P-014: Ofis, davetler ve roller modülü dokümanı

| | |
|---|---|
| **Tarih** | 2026-12-31 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/modules/02-office-invitations.md`; uyum için `00`, `02`, `04`, `05` ve `06` dokümanları |

## Öğrenci isteği

> basla yap hepsini her işten sonra commit at

Yapay zekânın "4B (ofis, davetler ve roller) modülünün dokümanını yazmaya başlayayım mı?" sorusuna cevaptır. "Hepsini" isteği `CLAUDE.md` gereği adımlara bölündü: önce bu doküman, sonra kod promptu ayrı commitlerle yazılır, kod ikisi onaylanınca başlar. Aşağıdaki detaylı promptu yapay zekâ yazdı.

## Referans dokümanlar

- `docs/02-functional-requirements.md`: FR-OFF-01 – FR-OFF-07, FR-AUTH-07, BR-01 – BR-04, BR-18, AC-03, AC-12
- `docs/03-technical-architecture.md`: AR-11 – AR-13, AR-16 – AR-22, AR-28
- `docs/04-database-design.md`: `roles`, `offices`, `invitations`, `agents`, `owners`, `locations`; 6, 7, 9 ve 12. bölüm
- `docs/05-ui-ux-guidelines.md`: SCR-05, SCR-24 – SCR-28, 3, 4 ve 6. bölüm
- `docs/06-authentication-authorization.md`: 2 – 9. bölüm, AU-01 – AU-13, K19, K21
- `docs/modules/01-account-session.md`: oturum ve rol bilgisi

## Prompt

### Amaç ve kapsam

`docs/modules/02-office-invitations.md` dosyasını yaz. Doküman ofis kurma ve düzenleme, davet gönderme ve yanıtlama, danışman yönetimi, dört rolün ana sayfası ve alt menüsü ile başlangıç verisini kapsar. İlan, bildirim ve mal sahibi listesi sonraki modüllere bırakılır. Kod promptu bu dokümandan üretilecektir.

### İçerik

1. Kapsam ve gereksinimlerin karşılandığı ekranlar
2. Davetin durumları
3. Akışlar ve aksaklıkta davranış
4. Ekranlar, role göre ana sayfa ve menü
5. Birlikte yazılan belgeler ve başlangıç verisi
6. Security Rules koşulları ve backend'in uygulayamadıkları
7. Numaralı test senaryoları, kod adımları, bitme koşulu

### Kurallar

- Onaylı kararlar tekrar tartışılmaz, numarasıyla atıf yapılır.
- Onaylı dokümanlarda cevabı olmayan durumlar yeni karar olarak onaya sunulur.
- Her yetki kuralının geçen ve reddedilen testi yazılır (AU-13).
- Menüde ve ana sayfada yalnızca bitmiş modüller görünür (K25).
- Her kod adımı Chrome'da denenebilen, uçtan uca bir parça bırakır.

### Kabul kriterleri

- FR-OFF gereksinimlerinin yedisi de bir ekrana bağlıdır.
- Rol değiştiren her geçiş için birlikte yazılan belgeler ve reddetme testleri bellidir.
- Diğer dokümanlarla çelişki kalmamıştır.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** `docs/modules/02-office-invitations.md`: beş akış, beş ekran, 21 test senaryosu, altı kod adımı.
- **Diğer dokümanlarda değişen:** `02`'ye ofis adı ve adres sınırı; `04`'e birlikte yazılan belgeler ve iki dizin; `05`'te mal sahibinin ana sayfasına davet bandı; `06`'ya kartın yeniden etkinleşmesi ve backend'in uygulayamadığı iki kontrol; yol haritasına bağlantı ve e-posta riski eklendi.
- **Tasarımda bulunan:** Mal sahibi daveti bir `owners` kaydı istiyordu ama kaydı oluşturan ekran sonraki modüldeydi. Ofisten çıkarılan danışman, eski kartı durduğu ve yalnızca kart oluşturmaya izin verildiği için bir daha danışman olamazdı. Uygulamanın davet e-postası gönderemeyeceği hiçbir yerde yazmıyordu. Üçü de K26, K27 ve K30 ile çözüldü.
- **Öğrenci incelemesi:** "Onaylıyorum, başla". K26 – K31 kararları kabul edildi.
- **Test:** Doküman olduğu için kod testi yok.
