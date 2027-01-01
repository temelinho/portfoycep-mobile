# Prompt Kaydı

Bu klasör, projede yapay zekâya verilen promptların sıralı kaydıdır. Amaç, her doküman ve kod parçasının hangi gereksinimden ve hangi prompttan çıktığını geriye doğru izleyebilmektir.

## Kurallar

1. **Önce prompt, sonra çıktı.** Bir modülün prompt dosyası yazılıp onaylanmadan o modülün kodu üretilmez.
2. **Her iş bir numara alır.** Numara `P-001` biçimindedir ve tekrar kullanılmaz. Dosya adı `001-konu.md` olur.
3. **Promptlar dokümana dayanır.** Her prompt, dayandığı `docs/` dosyalarını "Referans dokümanlar" bölümünde belirtir.
4. **Düzeltmeler de kaydedilir.** Çıktı beğenilmez veya hata çıkarsa düzeltme promptu aynı dosyanın "Düzeltme promptları" tablosuna eklenir; eski prompt silinmez.
5. **Sonuç dürüst yazılır.** Çalışmayan, elle düzeltilen veya eksik kalan kısımlar "Sonuç ve inceleme" bölümünde belirtilir.
6. **Commit, prompt numarasını taşır.** Commit mesajının sonuna `Prompt: P-001` satırı eklenir. Ayrıntılar: [CONTRIBUTING.md](../../CONTRIBUTING.md)

Bir promptun ürettiği commitleri bulmak için:

```bash
git log --oneline --grep="Prompt: P-002"
```

Yeni kayıt açarken [_template.md](_template.md) kopyalanır.

## Durumlar

| Durum | Anlamı |
|---|---|
| Taslak | Prompt veya çıktısı yazıldı, henüz onaylanmadı |
| Onaylandı | Çıktı incelendi ve kabul edildi |
| Revize | Onaydan sonra gereksinim değişti, güncelleme yapılıyor |

## Kayıtlar

| No | Tarih | Konu | Çıktı | Durum |
|---|---|---|---|---|
| [P-001](001-readme-structure.md) | 2026-12-17 | README'nin PDD yapısına uyarlanması | `README.md` | Onaylandı |
| [P-002](002-prompt-tracking.md) | 2026-12-22 | Prompt kaydı ve commit düzeni | `docs/prompts/`, `CONTRIBUTING.md` | Onaylandı |
| [P-003](003-project-overview.md) | 2026-12-22 | Proje genel bakış dokümanı | `docs/01-project-overview.md` | Onaylandı |
| [P-004](004-functional-requirements.md) | 2026-12-22 | Fonksiyonel gereksinimler dokümanı | `docs/02-functional-requirements.md` | Onaylandı |
| [P-005](005-technical-architecture.md) | 2026-12-22 | Teknik mimari dokümanı | `docs/03-technical-architecture.md` | Onaylandı |
| [P-006](006-database-design.md) | 2026-12-22 | Veritabanı tasarımı dokümanı | `docs/04-database-design.md` | Onaylandı |
| [P-007](007-roadmap.md) | 2026-12-22 | Yol haritası | `docs/00-roadmap.md` | Onaylandı |
| [P-008](008-ui-ux-guidelines.md) | 2026-12-22 | UI/UX dokümanı | `docs/05-ui-ux-guidelines.md` | Onaylandı |
| [P-009](009-authentication-authorization.md) | 2026-12-22 | Kimlik doğrulama ve yetkilendirme dokümanı | `docs/06-authentication-authorization.md` | Onaylandı |
| [P-010](010-project-setup.md) | 2026-12-22 | Proje kurulumu | Flutter projesi, `lib/core/`, `firestore.rules`, CI | Kod bitti, Android denemesi bekliyor |
| [P-011](011-claude-rules.md) | 2026-12-26 | Yapay zekâ çalışma kuralları | `CLAUDE.md` | Onaylandı |
| [P-012](012-account-session-doc.md) | 2026-12-27 | Hesap ve oturum modülü dokümanı | `docs/modules/01-account-session.md` | Onaylandı |
| [P-013](013-account-session-code.md) | 2026-12-27 | Hesap ve oturum modülü kodu | `lib/`, `firestore.rules`, `rules_test/`, `test/` | Kod bitti, deneme bekliyor |
| [P-014](014-office-invitations-doc.md) | 2026-12-31 | Ofis, davetler ve roller modülü dokümanı | `docs/modules/02-office-invitations.md` | Onaylandı |
| [P-015](015-office-invitations-code.md) | 2026-12-31 | Ofis, davetler ve roller modülü kodu | `lib/`, `firestore.rules`, `rules_test/`, `test/`, `tool/seed/` | Kod bitti, deneme bekliyor |
| [P-016](016-account-types.md) | 2026-12-31 | Hesap türleri | `docs/`, `lib/`, `firestore.rules`, `rules_test/`, `test/` | Kod bitti, deneme bekliyor |
| [P-017](017-invitation-email.md) | 2027-01-01 | Davet e-postası | `docs/`, `tool/mailer/`, `lib/`, `test/` | Bitti |
| [P-018](018-design-refresh.md) | 2027-01-01 | Arayüz yenileme | `docs/design/`, `docs/05-ui-ux-guidelines.md`, `lib/`, `assets/` | Tamamlandı |
| [P-019](019-implementation-plan.md) | 2027-01-01 | Kalan işler için uygulama planı | `docs/07-implementation-plan.md` | Onaylandı |
| [P-020](020-portfolio.md) | 2027-01-01 | Portföy modülü | `docs/modules/03-portfolio.md`, ilan kodu ve kuralları | Tamamlandı |
| [P-021](021-search-favorites.md) | 2027-01-01 | Arama ve favoriler modülü | `docs/modules/04-search-favorites.md`, arama ve favori kodu | Tamamlandı |
| [P-022](022-appointments-notifications.md) | 2027-01-01 | Randevular ve bildirimler modülü | `docs/modules/05-appointments-notifications.md`, randevu ve bildirim kodu | Tamamlandı |
| [P-023](023-offers.md) | 2027-01-01 | Teklifler modülü | `docs/modules/06-offers.md`, teklif kodu | Tamamlandı |
| [P-024](024-customers-requests.md) | 2027-01-01 | Müşteriler ve talepler modülü | `docs/modules/07-customers-requests.md`, müşteri ve talep kodu | Tamamlandı |
| [P-025](025-reports.md) | 2027-01-01 | Raporlar modülü | `docs/modules/08-reports.md`, rapor kodu | Tamamlandı |
| [P-026](026-delivery.md) | 2027-01-01 | Teslim hazırlığı | Örnek veri, kabul kontrolü, APK | Tamamlandı, deneme bekliyor |
| [P-027](027-agent-name.md) | 2027-01-01 | "Danışman" yerine "Emlakçı" | Metinler, e-posta, testler, dokümanlar | Tamamlandı |
| [P-028](028-waiting-accounts.md) | 2027-01-01 | Ofise katılmamış hesapların yetkisi | Kurallar, ekranlar, testler | Tamamlandı |
| [P-029](029-real-images.md) | 2027-01-01 | Gerçekçi görseller ve yeni logo | Örnek fotoğraflar, kapaklar, logo, simgeler | Uygulanıyor |
