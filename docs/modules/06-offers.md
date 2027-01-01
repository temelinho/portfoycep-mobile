# Modül 06 – Teklifler

| | |
|---|---|
| **Durum** | Onaylandı (plan onayı, K43) |
| **Prompt** | [P-023](../prompts/023-offers.md) |
| **Aşama** | 8 ([yol haritası](../00-roadmap.md)) |
| **Dayandığı dokümanlar** | [02](../02-functional-requirements.md) 5., 7., 9. ve 10. bölüm, [04](../04-database-design.md) 4. ve 7. bölüm, [05](../05-ui-ux-guidelines.md) SCR-07, 14, 15, [06](../06-authentication-authorization.md) |

Müşteri yayındaki ilana teklif verir. Danışman kabul eder, reddeder veya karşı teklif verir. Kabul edilen teklif ilanı kapatır. Her hareket geçmişte kalır.

## 1. Gereksinimler

| Gereksinim | Nerede karşılanır |
|---|---|
| FR-OFR-01 Teklif verme | SCR-07 |
| FR-OFR-02, 03 Karar ve pazarlık | SCR-15 |
| FR-OFR-04 Geçmiş | SCR-15 |
| FR-OFR-05, 06, 07 Listeler | SCR-14 |
| BR-12, BR-13, BR-15 Kapanış ve devir | SCR-07, SCR-15 |
| BR-18 Açık teklif varken ofis kurulmaz, davet kabul edilmez | Ofis kurma, davetler |

## 2. Kararlar

| No | Karar | Gerekçe |
|---|---|---|
| K57 | Not isteğe bağlıdır ve mal sahibi dahil bütün taraflara görünür; formda yazar. Ret gerekçesi zorunludur ve aynı yerde saklanır | Geçmiş tek yerden okunur, müşteri neden reddedildiğini görür |
| K58 | SCR-14 "Açık" ve "Sonuçlanan" sekmelerinden oluşur | Sırası gelen teklif kapanmışların arasında kaybolmaz |
| K59 | Satışı bozulup yeniden yayına alınan ilanda, teklifi kabul edilmiş müşteri de yeniden teklif verebilir | Bir ilandaki bütün pazarlık tek belgedir (BR-10); başka yolu kalmaz |
| K60 | Bir işlem, kullanıcının gördüğü son hareket numarasıyla yapılır; arada yeni hareket olduysa durur | Danışman görmediği bir tutarı kabul edemez |

## 3. Akış

| İşlem | Kim | Önce | Sonra | Koşul |
|---|---|---|---|---|
| Teklif ver | MÜ | Yok, Reddedildi, Geri çekildi, Kabul edildi | Beklemede | İlan yayında |
| Karşı teklif | ED | Beklemede | Karşı teklif | Yeni tutar |
| Karşı teklifi onayla | MÜ | Karşı teklif | Beklemede | Tutar aynı |
| Yeni tutar öner | MÜ | Karşı teklif | Beklemede | Yeni tutar |
| Geri çek | MÜ | Beklemede, Karşı teklif | Geri çekildi | – |
| Reddet | ED | Beklemede, Karşı teklif | Reddedildi | Gerekçe |
| Kabul et | ED | Beklemede | Kabul edildi | İlan yayında; ilan birlikte kapanır |

- Her işlem `offers` belgesini ve `offer_events/{sıra}` kaydını birlikte yazar.
- Kabul; teklifi, hareketi, ilanı, ilan kaydını ve danışman sayacını tek transaction ile yazar. Kalan teklif ve randevular K52'deki gibi kapatılır.
- İlan devredilince açık teklifler yeni danışmana geçer. Sonuçlananlarda eski danışman kalır; müşteri yeniden teklif verirse güncel danışman yazılır.
- İlan pasifken pazarlık sürer, kabul edilemez (BR-14).

### Bildirim

| Tür | Alan |
|---|---|
| `offer_received` (teklif ve yeni tutar), `offer_approved` (karşı teklif onayı) | Danışman, mal sahibi |
| `offer_countered`, `offer_accepted`, `offer_rejected` | Müşteri, mal sahibi |

Mal sahibinin bildirimi `owners` kimliğine yazılır. Aynı teklifte aynı tür yinelenebildiği için kimliğe hareket numarası eklenir.

## 4. Ekranlar

| Ekran | Rol | İçerik |
|---|---|---|
| SCR-14 Teklifler | Herkes | Açık ve Sonuçlanan; ilan başlığı, tutar, durum, "Sıra sizde" |
| SCR-15 Teklif ayrıntısı | Herkes | İlan fiyatı, son tutar, durum, geçmiş; ofise müşterinin adı ve telefonu; düğmeler |
| SCR-07 | MÜ | "Teklif ver" veya açık teklif varsa "Teklifimi gör" |
| SCR-05 | Herkes | Son 3 açık teklif |

Alt menüye ED ve MS için "Teklifler" eklenir. MÜ ve OS ana sayfadan açar (K18, K42).

Kabul ve "Satıldı yap" penceresi kaç teklifin reddedileceğini ve kaç randevunun iptal edileceğini yazar.

## 5. Yetkilendirme

| İşlem | Kural |
|---|---|
| Okuma | Müşterisi, danışmanı, ofis yöneticisi, bağlı mal sahibi; başka müşteri okuyamaz (AC-08) |
| Yazma | 3. bölümdeki her satır ayrı kuraldır; hareket kaydı olmadan durum veya tutar değişmez |
| Kabul | İlan aynı istekte kapanır ve `acceptedOfferId` bu tekliftir; mal sahibi kabul edemez (AC-09) |
| Hareket | Yalnızca eklenir, değiştirilemez ve silinemez; tutarı teklifinkiyle aynıdır |
| İletişim | Müşteri ve ofis tarafı okur |

## 6. Testler

| No | Senaryo | Tür |
|---|---|---|
| TS-71 | Teklif verme ve yeniden verme; yayında olmayan ilan, başkası adına, hareketsiz, geçersiz tutar reddedilir | Kural |
| TS-72 | Pazarlık; sırası gelmeyen taraf (BR-11), mal sahibi (AC-09), başka danışman reddedilir | Kural |
| TS-73 | Okuma; başka müşteri (AC-08), başka ofis (AC-11), mal sahibine kapalı iletişim | Kural |
| TS-74 | Kabul ve ilanın kapanması (AC-07), ilansız kabul, pasif ilan, kapanışta ret, devir | Kural |
| TS-75 | Teklif bildirimleri | Kural |
| TS-76 | Repository işlemleri, geçmiş, K60, kabul, devir | Dart |
| TS-77 | Teklif formu, "Teklifimi gör" | Ekran |
| TS-78 | Role ve duruma göre düğmeler, kabul penceresi | Ekran |
| TS-79 | Liste, ana sayfa, BR-18 | Ekran |
