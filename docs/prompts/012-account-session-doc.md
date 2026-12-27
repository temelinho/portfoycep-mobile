# P-012: Hesap ve oturum modülü dokümanı

| | |
|---|---|
| **Tarih** | 2026-12-27 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/modules/01-account-session.md`; uyum için `docs/00-roadmap.md`, `docs/03-technical-architecture.md`, `docs/05-ui-ux-guidelines.md` |

## Öğrenci isteği

> Dokümana başla

Yapay zekânın "Giriş modülünün dokümanını yazmaya başlayayım mı?" sorusuna cevaptır. Aşağıdaki detaylı promptu yapay zekâ, bu istek ve referans dokümanlar üzerinden yazdı.

## Referans dokümanlar

- `docs/02-functional-requirements.md`: FR-AUTH-01 – FR-AUTH-09, 11. bölüm, AC-01, AC-02
- `docs/03-technical-architecture.md`: AR-05 – AR-15, AR-20
- `docs/04-database-design.md`: `users` alanları
- `docs/05-ui-ux-guidelines.md`: SCR-01 – SCR-05, SCR-30, SCR-31
- `docs/06-authentication-authorization.md`: 1. ve 2. bölüm, AU-01, AU-06 – AU-13, K19, K20

## Prompt

### Amaç ve kapsam

PortföyCep'in ilk kod modülü için `docs/modules/01-account-session.md` dosyasını yaz. Doküman kayıt, giriş, çıkış, oturum, parola sıfırlama, e-posta doğrulama, profil ve ayarları kapsar. Ofis kurma ve davetler ayrı modül dokümanına bırakılır. Kod promptu bu dokümandan üretilecektir.

### İçerik

1. Kapsam ve kapsam dışı
2. Gereksinimlerin karşılandığı ekranlar
3. Oturum durumları ve her durumda açılan ekran
4. Akışlar ve her adımın başarısız olması hâlinde davranış
5. Ekranların içeriği
6. Yazılan veriler ve Security Rules koşulları
7. Diğer modüllerle ilişki
8. Numaralı test senaryoları
9. Kod adımları ve bitme koşulu

### Kurallar

- Onaylı dokümanlardaki kurallar tekrar tartışılmaz, numarasıyla atıf yapılır.
- Onaylı dokümanlarda cevabı olmayan durumlar açıkça çözülür; yeni karar gerekiyorsa onaya sunulur.
- Her yetki kuralının geçen ve reddedilen testi yazılır (AU-13).
- Kod adımları, ekranlar Chrome'da olabildiğince erken görünecek biçimde sıralanır.

### Kabul kriterleri

- FR-AUTH gereksinimlerinin dokuzu da bir ekrana bağlıdır.
- Oturumun her durumu için açılacak ekran bellidir.
- `03`, `05` ve yol haritasıyla çelişki kalmamıştır.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** `docs/modules/01-account-session.md`: oturum durumları, dört akış, 17 test senaryosu, yedi kod adımı.
- **Diğer dokümanlarda değişen:** `03`'te oturum durumlarına "kayıt eksik" ve "okunamadı" eklendi. `05`'te kayıt ekranı, kaydı yarım kalan kullanıcıya da açıldı. Yol haritasında 4. aşama ikiye bölündü.
- **Tasarımda bulunan:** `06` yarım kalan kaydın tamamlatılacağını söylüyordu ama hangi ekranda olacağı yazılı değildi. Ayrıca internet yokken Firestore'un "belge yok" cevabı yarım kayıt sanılabilirdi; bu karar yalnızca sunucu cevabına bağlandı.
- **Öğrenci incelemesi:** "Onaylıyorum, pushla". K23–K25 kararları kabul edildi.
- **Test:** Doküman olduğu için kod testi yok.
