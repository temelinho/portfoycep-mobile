# P-009: Kimlik doğrulama ve yetkilendirme dokümanı

| | |
|---|---|
| **Tarih** | 2026-12-22 |
| **Aşama** | Doküman |
| **Araç** | Claude Code (Claude Opus 5.6) |
| **Durum** | Onaylandı |
| **Çıktı** | `docs/06-authentication-authorization.md`; uyum için `docs/00-roadmap.md`, `docs/04-database-design.md`, `docs/05-ui-ux-guidelines.md` |

## Öğrenci isteği

> onaylıyorum, 06'ya geç

Aşağıdaki detaylı promptu yapay zekâ, bu istek ve referans dokümanlar üzerinden yazdı.

## Referans dokümanlar

- `docs/02-functional-requirements.md`: roller, durum geçişleri, BR-01 – BR-19, 15. bölümdeki kısıtlar
- `docs/03-technical-architecture.md`: AR-11 – AR-13, AR-27 – AR-29, AR-32
- `docs/04-database-design.md`: koleksiyonlar, `roles.permissions` (K12), 7. ve 8. bölümler
- `docs/05-ui-ux-guidelines.md`: ekranların izinli rolleri

## Prompt

### Amaç ve kapsam

PortföyCep için `docs/06-authentication-authorization.md` dosyasını yaz. Doküman, kullanıcının kim olduğunun nasıl doğrulandığını ve neyi yapabildiğini tanımlar. `firestore.rules` dosyası ve kural testleri bu dokümandan üretilecektir.

### İçerik

1. Kayıt, giriş, çıkış, parola sıfırlama, e-posta doğrulama ve oturum davranışı
2. Rolün nasıl kazanıldığı ve kaybedildiği; her geçişte backend'in doğruladığı koşullar
3. İzin listesi ve rollere dağılımı (`roles` koleksiyonunun içeriği)
4. Koleksiyon bazında yetki matrisi (oluşturma, okuma, güncelleme, silme)
5. İzin ile kayıt sahipliğinin birlikte nasıl kontrol edildiği
6. Security Rules'un ortak yapısı ve yazım kuralları
7. Kötüye kullanım senaryoları ve alınan önlemler
8. Backend'in tam uygulayamadığı kontroller
9. Yetki test planı

### Kurallar

- Kullanıcı hiçbir yolla kendi rolünü yükseltemez; her rol geçişi başka bir belgeyle doğrulanır.
- İzin merkezi olarak `roles` belgesinden, sahiplik kaydın kendisinden okunur. İkisi birlikte aranır.
- Ofisten çıkarılan danışman, eski kayıtlarına erişimini hemen kaybeder.
- Matris, `02`'deki gereksinimlerle ve `05`'teki ekran rolleriyle çelişmesin.
- Rol geçişleri Firestore emülatöründe denensin, sonucu bu dosyaya yazılsın.
- Ekran bazında roller tekrar yazılmasın, `05`'e atıf yapılsın.

### Kabul kriterleri

- `04`'teki 17 ana ve 6 alt koleksiyonun hepsi matriste var.
- Dört rolün hepsi için izin listesi var.
- Her rol geçişi için en az bir izinli ve bir yasak test tanımlı.

## Düzeltme promptları

| Sıra | İstek | Neden | Değişen |
|---|---|---|---|

## Sonuç ve inceleme

- **Üretilen:** `docs/06-authentication-authorization.md`: rol geçişleri, 21 izin, 23 koleksiyonun yetki matrisi, kötüye kullanım senaryoları ve test planı.
- **Diğer dokümanlarda değişen:** `05`'te davetler e-posta doğrulanmadan önce görünüyordu, K19 ile uyumlu hâle getirildi. `04`'teki örnek izin adı düzeltildi. Yol haritasına bir risk eklendi.
- **Tasarımda bulunan:** Sahiplik yalnızca `agentId` ile kontrol edilseydi, ofisten çıkarılan danışman eski ilanlarının gizli bilgisini okuyabilirdi. Ofis koşulu eklendi ve denendi.
- **Öğrenci incelemesi:** "Onaylıyorum". K19–K21 kararları kabul edildi.
- **Test:** Taslak kurallarla Firestore emülatöründe 27 deneme yapıldı, hepsi geçti (aşağıda). Deneme kuralları geçiciydi, repoya eklenmedi. Mal sahibi daveti kabulünde `owners` belgesinin güncellenmesi ve profil güncellemesinin alan sınırı bu denemelerde yoktu; 4. aşamada test edilecek.

| Denenen | Deneme |
|---|---|
| Kayıtta yalnızca müşteri rolü, başkasının belgesinin okunamaması | 2 |
| Ofis kurma; var olan veya olmayan ofisin sahibi olunamaması | 3 |
| Danışman daveti: kabul, davetsiz ve başkasının davetiyle katılma, doğrulanmamış e-posta, rolü veya ofisi değiştirme, ikinci kullanım, davet sorgusu | 8 |
| Mal sahibi daveti: kabul, fazladan kayıt ekleyememe, ikinci ofis | 2 |
| Davet oluşturma yetkisi | 1 |
| Danışman çıkarma; öncesinde ve sonrasında gizli bilgi erişimi | 5 |
| Randevuda iletişim bilgisi ve danışman notu gizliliği | 2 |
| Bildirim yazma ve okuma | 2 |
| İzin listesinin değiştirilememesi, oturumsuz erişim | 2 |
