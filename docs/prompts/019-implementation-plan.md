# P-019: Kalan işler için uygulama planı

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/07-implementation-plan.md` |

## Öğrenci isteği

> kalan işleri yaz bi ne kaldı

> kalan işleri bugun bitirmek için bir implementasyon planı yap

Planın onayı:

> planı başlat ve bitene kadar devam et her bir adım bittiğinde commit atacaksın

## Referans dokümanlar

- `docs/00-roadmap.md`, `docs/02-functional-requirements.md`, `docs/04-database-design.md`, `docs/05-ui-ux-guidelines.md`

## Prompt

### Amaç ve kapsam

Kalan altı modülü ve teslimi bugüne sığdıran, saatli bir uygulama planı yaz. Süreleri tahminle değil, önceki modüllerin commit saatlerinden çıkar. Modülleri birbirine bağımlılık sırasına koy; her modülde eklenecek ekranları ve koleksiyonları yaz ve hocanın 15 ekran, 15 koleksiyon şartının ne zaman sağlandığını göster. Süre yetmezse neyin erteleneceğini şimdiden belirle. Öğrencinin yapması gereken işleri ve plan onayının neleri kapsadığını açıkça yaz.

### Kabul kriterleri

- Zorunlu her gereksinim bir adımda yer alır, isteğe bağlı olup yapılmayacaklar listelidir.
- Ekran ve koleksiyon toplamları `04` ve `05` ile aynıdır.
- Test, güvenlik kuralı ve kayıt adımları süre için atlanmaz.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** 22 kod adımlık plan; 17.45'te başlanırsa 23.40'ta biter.
- **İncelemede bulunan:** Bildirimler yol haritasında taleplerle birlikteydi. Randevular bildirim gerektirdiği için 3. modüle alındı.
- **Test:** Yalnızca doküman, kod değişmedi.
