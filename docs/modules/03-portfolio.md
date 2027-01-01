# Modül 03 – Portföy

| | |
|---|---|
| **Durum** | Onaylandı (plan onayı, K43) |
| **Prompt** | [P-020](../prompts/020-portfolio.md) |
| **Aşama** | 5 ([yol haritası](../00-roadmap.md)) |
| **Dayandığı dokümanlar** | [02](../02-functional-requirements.md) 2., 9. ve 10. bölüm, [04](../04-database-design.md), [05](../05-ui-ux-guidelines.md) SCR-07, 08, 09, 18, [06](../06-authentication-authorization.md) 4 – 7. bölüm |

Danışman mal sahibini kaydeder, ilanı taslak olarak hazırlar, fotoğraf ekler ve yayına alır. Ofis yöneticisi ofisin bütün ilanlarını yönetir ve ilanı başka danışmana devreder. Mal sahibi kendi mülklerini görür.

## 1. Kapsam

| Bu modülde | Sonra |
|---|---|
| Mal sahibi kaydı (SCR-18), var olan kayda davet | Davet ve devir bildirimi: randevular modülü |
| İlan formu, fotoğraflar, portföy, ilan ayrıntısı | İlan arama ve favori düğmesi: arama modülü |
| Durum değiştirme, silme, devir, işlem kaydı | Kapanan ilanın randevu ve tekliflerinin kapatılması (BR-12, BR-13), devirde taşınması (BR-15): ilgili modüller |

## 2. Gereksinimler

| Gereksinim | Nerede karşılanır |
|---|---|
| FR-PRP-01, 02, 04 İlan oluşturma ve düzenleme | SCR-08 |
| FR-PRP-03 Fotoğraflar | SCR-08, 3. adım |
| FR-PRP-05, 06 Durum, silme | SCR-07 |
| FR-PRP-07 Mal sahibi kaydı | SCR-18 ve ilan formundaki seçim paneli |
| FR-PRP-08 Mülklerim | SCR-09, mal sahibi görünümü |
| FR-PRP-09 Devir | SCR-07; SCR-25'ten danışmanın ilanlarına geçilir |
| FR-PRP-10 İşlem kaydı | `activity_logs`; ofis yöneticisi SCR-07'de görür |
| FR-PRP-11 Adres ve mal sahibi gizliliği | `property_private` ve kuralları |

## 3. Kararlar

| No | Karar | Gerekçe |
|---|---|---|
| K44 | Fotoğraf belgesinin kimliği 0 – 9 arası tek hanedir, sıra ayrı alandadır | En fazla 10 fotoğraf sınırını backend garanti eder |
| K45 | İşlem kaydının kimliği `{ilan no}_{revision}`; `action` değişen alanın adıdır; kaydı yapanın adı ve gerekçe de tutulur | Fiyat, durum veya danışman kayıtsız değiştirilemez; kural ikisini birlikte doğrular |
| K46 | Mal sahibi ilan taslak olarak kaydedilirken seçilir | Yayına alırken eksik kalabilecek tek şey fotoğraftır |
| K47 | İlan listeleri geniş ekranda da tek sütundur | Danışman listesiyle aynı görünüm |

## 4. Akışlar

### İlan oluşturma

1. Portföy ekranında "İlan ekle". Birinci adım: işlem türü, mülk türü, başlık, fiyat, il, ilçe, mal sahibi.
2. İkinci adım: alan, oda sayısı (arsa, ofis ve dükkânda sorulmaz), açıklama, özellikler, açık adres, ofis içi not.
3. İkinci adımın sonunda `properties`, `property_private/details` ve danışmanın ilan sayısı birlikte yazılır. İlan numarası 8 haneli rastgele sayıdır.
4. Üçüncü adımda fotoğraflar eklenir. "Yayına al" en az bir fotoğraf olunca açılır (BR-05, AC-04).

Taslak kaydedilmeden çıkılırsa "Girdiğiniz bilgiler kaydedilmedi" uyarısı verilir.

### Fotoğraf

Seçilen her fotoğraf 200 KB altına küçültülür ve sırayla yüklenir. Başarısız olan fotoğraf tek başına yeniden denenir. Birinci sıradaki fotoğraf kapaktır ve küçük resmi ilan belgesinde tutulur. Yayındaki veya pasif ilanın son fotoğrafı silinemez.

### Durum değiştirme

| Düğme | Geçiş | Pencere |
|---|---|---|
| Yayına al | Taslak, Pasif → Yayında | Yok |
| Pasife al | Yayında → Pasif | Onay |
| Satıldı yap / Kiralandı yap | Yayında → Satıldı veya Kiralandı | Onay |
| Yeniden yayına al | Satıldı, Kiralandı → Yayında | Gerekçe zorunlu |
| Taslağı sil | – | Onay; alt belgelerle birlikte silinir |

Kapanan ilan danışmanın açık ilan sayısından düşer, yeniden açılınca eklenir. Ofisten ayrılmış danışmanın kapanmış ilanı yeniden açılamaz.

### Devir

Ofis yöneticisi listeden yeni danışmanı seçer. İlanın danışmanı, iki danışmanın ilan sayısı ve işlem kaydı birlikte yazılır. Kapanmış ilan devredilmez (K15).

## 5. Ekranlar

| Ekran | Rol | İçerik |
|---|---|---|
| SCR-07 İlan ayrıntısı | Herkes | Fotoğraflar, fiyat, durum, bilgiler, özellikler, danışman. Yönetene ek olarak adres, mal sahibi, not ve işlem düğmeleri; ofis yöneticisine ilan geçmişi |
| SCR-08 İlan formu | ED; düzenlemede OS | Üç adım |
| SCR-09 Portföy / Mülklerim | OS, ED / MS | Yayında, Taslak, Pasif, Kapanan sekmeleri; mal sahibinde tek liste |
| SCR-18 Mal sahipleri | OS, ED | Ad, telefon, hesap durumu; ekleme, düzenleme, OS için davet |

Alt menüye "Portföy" (OS, ED) ve "Mülklerim" (MS) eklenir. Ana sayfada yayında, taslak ve pasif ilan sayıları görünür.

## 6. Yetkilendirme

| İşlem | Kural |
|---|---|
| İlan okuma | Yayındaysa herkes; değilse danışmanı (şu anki ofisinde), ofis yöneticisi, bağlı mal sahibi |
| İlan oluşturma | Danışman, kendi adına, kendi ofisinde, ofisin mal sahibi kaydıyla; sayaç bir artar |
| Bilgi düzenleme | Açık ilanda yönetenler; mal sahibi yalnızca taslakta değişir; fiyat değişirse işlem kaydı zorunlu |
| Durum değişikliği | `02` 9. bölümdeki geçişler; işlem kaydı zorunlu |
| Devir | Yalnızca ofis yöneticisi, ofisinin etkin danışmanına |
| Gizli belge | Yalnızca yönetenler okur ve yazar |
| Fotoğraf | İlanı okuyabilen okur, yöneten yazar |
| İşlem kaydı | Yalnızca ilan değişikliğiyle birlikte oluşur; değişmez ve silinmez (BR-17) |

Yöneten: ilanın danışmanı veya ofis yöneticisi.

## 7. Testler

| No | Senaryo | Tür |
|---|---|---|
| TS-46 | İlan oluşturma; başkası adına, başka ofise, sayaçsız, hatalı alanla reddedilir | Kural |
| TS-47 | Düzenleme; başkasının ilanı (AC-05), kayıtsız fiyat değişikliği, yayındayken mal sahibi değişikliği reddedilir | Kural |
| TS-48 | Durum geçişleri; fotoğrafsız yayın (AC-04), tanımsız geçiş reddedilir | Kural |
| TS-49 | Okuma; müşteri taslağı ve gizli belgeyi okuyamaz, ayrılan danışman okuyamaz | Kural |
| TS-50 | Fotoğraf sınırları ve yetkisi | Kural |
| TS-51 | Devir ve işlem kaydının değişmezliği | Kural |
| TS-52 | Mal sahibi kaydı: danışman yalnızca kendi eklediğini görür ve düzenler | Kural |
| TS-53 | Repository işlemlerinin yazdığı belgeler | Dart |
| TS-54 | Form adımları, eksik alan, taslak ve yayın | Ekran |
| TS-55 | Role ve duruma göre ayrıntı düğmeleri | Ekran |
| TS-56 | Portföy sekmeleri, Mülklerim, mal sahipleri | Ekran |
