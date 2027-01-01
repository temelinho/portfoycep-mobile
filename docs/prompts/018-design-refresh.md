# P-018: Arayüz yenileme

| | |
|---|---|
| **Tarih** | 2027-01-01 |
| **Aşama** | Tasarım önerisi |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Tasarım seçimi bekleniyor |
| **Çıktı** | `docs/design/design-options.html` |

## Öğrenci isteği

> şimdi arayüze gelelim şu an arayuz cok kotu hiç begenmedim gercek uygulama vibei vermiyor bana ait olan yazilim şirketi klasoru ve temeltechnology.com sitesindeki tasarımı baz alarak bana yeni tasaarım onerilerinde bulun 2 3 tane benim onayladıgım üzerinden mplementasyon yapacagız

## İnceleme

Öğrencinin kendi sitesi temeltechnology.com ve kaynak klasörü incelendi.

| Özellik | Sitedeki değer |
|---|---|
| Vurgu rengi | `#7040cc`, koyusu `#5b2eb1` |
| Metin | `#1d1d1f`, ikincil `#515154` ve `#6e6e73` |
| Açık zemin | Beyaz, `#fbfbfd`, lila tonlar |
| Gece yüzeyi | `#0a0e27`, vurgusu `#d6bdff` |
| Biçim | Hap düğmeler, 18–28 px köşeler, sıkı aralıklı iri başlıklar, renk geçişli vurgu |

Uygulamanın bugünkü eksikleri: logo ve marka yok, görsel yok, bütün öğeler aynı ağırlıkta, hazır Material görünümü.

## Öneriler

Üç öneri aynı dört ekranla çizildi: giriş, ana sayfa, danışmanlar, ilan ayrıntısı.

| Öneri | Fikir |
|---|---|
| A. Aydınlık | Beyaz ve lila zemin, renk geçişli başlıklar, hap düğmeler, havada duran menü |
| B. Gece | Üstte lacivert alan ve büyük rakamlar, altında beyaz sayfa, saat sıralı günlük işler |
| C. Vitrin | İlan fotoğrafı önde, mor yalnızca düğme ve seçili öğelerde |

Çizimlerdeki kişiler, ilanlar ve sayılar uydurmadır. İlan, teklif ve randevu alanları ilgili modüller yazılınca gerçek veriyle dolar.

## Sonuç

Seçim bekleniyor. Seçilen öneri için uygulama promptu bu dosyaya eklenir ve ayrıca onaya sunulur; ondan önce kod yazılmaz.
