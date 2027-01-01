# Modül 05 – Randevular ve bildirimler

| | |
|---|---|
| **Durum** | Onaylandı (plan onayı, K43) |
| **Prompt** | [P-022](../prompts/022-appointments-notifications.md) |
| **Aşama** | 7 ([yol haritası](../00-roadmap.md)) |
| **Dayandığı dokümanlar** | [02](../02-functional-requirements.md) 4., 7., 9. ve 10. bölüm, [04](../04-database-design.md), [05](../05-ui-ux-guidelines.md) SCR-11, 12, 13, 23, [06](../06-authentication-authorization.md) |

Müşteri yayındaki ilan için saat seçip randevu ister. Danışman onaylar, reddeder, iptal eder veya tamamlar. Karşı taraf uygulama içi bildirim alır.

## 1. Gereksinimler

| Gereksinim | Nerede karşılanır |
|---|---|
| FR-APT-01 Randevu isteme | SCR-13 |
| FR-APT-02, 03, 04 Onay, ret, iptal, tamamlama | SCR-12 |
| FR-APT-05, 06, 07 Listeler | SCR-11 |
| FR-NTF-01, 02, 04, 05 Bildirimler | SCR-23 |
| FR-NTF-03 Okunmamış sayısı | SCR-05 üst çubuk |
| BR-13, BR-15 İlan kapanınca ve devredilince | SCR-07 işlemleri |

FR-APT-08 (uygulamasız müşteriye randevu) isteğe bağlıdır ve bugünkü planın dışındadır.

## 2. Kararlar

| No | Karar | Gerekçe |
|---|---|---|
| K51 | Randevu 09.00 – 17.00 arasında tam saatte başlar | 60 dakikalık son randevu 18.00'de biter (BR-07) |
| K52 | İlan kapanınca veya devredilince önce ilan, hemen ardından randevuları tek tek yazılır. Yarım kalırsa ilan sayfası yönetenlerce açıldığında tamamlanır | Kuralların 20 belge okuma sınırı kaç randevu olursa olsun aşılmaz. İlan kapandığı anda yeni randevu istenemez ve onaylanamaz |
| K53 | "Yaklaşan" sekmesinde saati gelmemiş beklemede ve onaylı randevular, "Geçmiş" sekmesinde kalanların hepsi bulunur | Reddedilen randevu yaklaşıyor görünmez |
| K54 | Saati geçmiş ama yanıtlanmamış talep "Yanıtlanmadı" olarak gösterilir, kayıt değişmez | Sunucuda zamanlanmış iş ücretsiz planda yoktur |
| K55 | Yalnızca kullanıcı belgesi ve okunmamış bildirimler canlı dinlenir; ayrıntı sayfaları açılışta ve "Yenile" ile okunur | Okuma kotası (NFR-09) |
| K56 | Davet yanıtının bildirimi `offices` kimliğine yazılır, ofis yöneticisi okur | Davet edilen kişi ofis yöneticisinin hesabını bilmez; mal sahibindeki `owners` yöntemiyle aynı |

## 3. Akışlar

### Randevu isteme

1. Yayındaki ilanda "Randevu iste" (yalnızca MÜ).
2. 30 günlük gün seçici ve saat düğmeleri. Danışmanın dolu saatleri, 2 saatten yakın ve 30 günden uzak saatler kapalıdır.
3. "Randevu iste" `appointments` ve `appointment_private/contact` belgelerini birlikte yazar.

Aynı saate birden fazla talep gelebilir; talep saati kilitlemez (BR-09).

### Karar

| İşlem | Kim | Birlikte yazılan |
|---|---|---|
| Onayla | ED, saati gelmeden | Saat kilidi oluşur; saat doluysa işlem durur ve çakışma yazılır (AC-06) |
| Reddet | ED, gerekçeyle | – |
| İptal et | ED veya MÜ, saati gelmeden, gerekçeyle | Onaylıysa kilit silinir |
| Tamamlandı yap | ED, saati gelince | İsteğe bağlı not, yalnızca ofis görür |
| İlan kapanması | ED, OS | Saati gelmemiş randevular `property_closed` nedeniyle iptal edilir |
| İlan devri | OS | Saati gelmemiş randevular ve kilitleri yeni danışmana geçer; yeni danışman o saatte doluysa devir yapılmaz |

### Bildirim

Asıl işlem bittikten sonra yazılır; yazılamazsa işlem geri alınmaz. Kimliği olaydan üretildiği için iki kez oluşmaz. Metin `type` ve `params` alanlarından üretilir.

| Tür | Alan |
|---|---|
| `appointment_requested` | Danışman |
| `appointment_approved`, `appointment_rejected` | Müşteri |
| `appointment_cancelled` | Karşı taraf |
| `invitation_accepted`, `invitation_rejected` | Ofis yöneticisi |
| `property_transferred` | Yeni danışman |

Teklif ve talep bildirimleri kendi modüllerinde eklenir.

## 4. Ekranlar

| Ekran | Rol | İçerik |
|---|---|---|
| SCR-11 Randevular | Herkes | Yaklaşan ve Geçmiş sekmeleri; tarih, ilan başlığı, durum |
| SCR-12 Randevu ayrıntısı | Herkes | Tarih, durum, gerekçe, ilan, danışman; yalnızca ofise müşterinin adı ve telefonu; duruma göre düğmeler |
| SCR-13 Randevu oluşturma | MÜ | Gün, saat, özet |
| SCR-23 Bildirimler | Herkes | En yeni önce; dokununca okunur ve kaydı açılır, tek tek silinir, tümü okundu yapılır |
| SCR-05 | Herkes | Zil ve okunmamış sayısı, en yakın 3 randevu |

Alt menüye MÜ, ED ve MS için "Randevu" eklenir. Ofis yöneticisi ana sayfadan açar (K18).

## 5. Yetkilendirme

| İşlem | Kural |
|---|---|
| Randevu okuma | Müşterisi, danışmanı (şu anki ofisinde), ofis yöneticisi, bağlı mal sahibi |
| Oluşturma | Müşteri, kendi adına, yayındaki ilana, geçerli saate; ilan bilgileri ilan belgesiyle aynı; iletişim belgesiyle birlikte |
| Karar | 3. bölümdeki tablo; her geçiş ayrı kuraldır |
| İletişim | Müşteri ve ofis tarafı okur, mal sahibi okuyamaz |
| Saat kilidi | Giriş yapan herkes okur; yalnızca onaylı randevuyla oluşur, randevu onaylı olmaktan çıkınca silinir |
| Bildirim | Yazan kaydın tarafıdır, alan karşı taraftır, tür kaydın durumuyla aynıdır; alan yalnızca `isRead` değiştirir veya siler |

## 6. Testler

| No | Senaryo | Tür |
|---|---|---|
| TS-62 | Randevu oluşturma; geçersiz saat, yayında olmayan ilan, başkası adına, iletişimsiz talep reddedilir | Kural |
| TS-63 | Karar; kilitsiz veya çakışan onay (AC-06), gerekçesiz ret, başkasının randevusu, geçmiş randevunun iptali reddedilir | Kural |
| TS-64 | Okuma; mal sahibi iletişimi, başka ofis ve başka müşteri randevuyu okuyamaz (AC-11) | Kural |
| TS-65 | İlan kapanınca iptal ve devirde taşıma | Kural |
| TS-66 | Bildirim yazma, okuma, okundu yapma, silme; ilgisiz kişiye ve sahte türde bildirim reddedilir | Kural |
| TS-67 | Repository işlemleri, çakışma, sekmeler, devir | Dart |
| TS-68 | Gün ve saat seçimi, talep | Ekran |
| TS-69 | Role ve duruma göre randevu düğmeleri | Ekran |
| TS-70 | Bildirimler, zil, okundu yapma | Ekran |
