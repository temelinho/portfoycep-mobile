# 🏠 PortföyCep

**Emlak Ofisi Portföy ve Müşteri Yönetimi**

PortföyCep, emlak ofislerinin portföy, müşteri, randevu ve teklif süreçlerini tek bir mobil uygulamadan yönetmesini sağlayan, çok rollü bir Flutter uygulamasıdır. Proje, **Prompt Driven Development (PDD)** yaklaşımıyla geliştirilmektedir.

> Mobil Yazılım Geliştirme (YZL403) dersi dönem projesi · İnönü Üniversitesi Yazılım Mühendisliği

---

## 🎯 Amaç

Emlak ofisleri işlerini çoğunlukla WhatsApp, defter ve Excel ile yürütür. PortföyCep; ilanları, müşteri taleplerini, yer gösterme randevularını ve teklifleri tek bir yerde toplayarak ofisin, danışmanların ve mal sahiplerinin aynı güncel bilgiyle çalışmasını sağlar.

## 👥 Kullanıcı Rolleri

| Rol | Yetkiler |
|---|---|
| **Ofis Sahibi (Admin)** | Ofis ayarları, danışman yönetimi, tüm portföy ve raporlar |
| **Emlak Danışmanı** | Kendi portföyü, müşterileri, randevuları ve teklifleri |
| **Mal Sahibi** | Kendi mülklerini, gelen teklifleri ve randevuları görüntüleme |
| **Müşteri (Alıcı / Kiracı)** | İlanları inceleme, favorilere ekleme, randevu ve teklif talebi |

Yetkilendirme yalnızca arayüzde değil, **Firestore Security Rules** ile backend tarafında da uygulanır.

## ✨ Modüller

- 🔐 Kimlik doğrulama ve rol yönetimi
- 🏘️ Portföy (ilan) yönetimi: fotoğraf, konum, fiyat, durum
- 🔎 Gelişmiş ilan arama ve filtreleme
- 📅 Yer gösterme randevuları
- 💬 Teklif ve pazarlık takibi
- 👤 Müşteri talep ve eşleştirme
- 🔔 Bildirimler
- 📊 Ofis ve danışman raporları

## 🛠️ Teknolojiler

| Katman | Teknoloji |
|---|---|
| Mobil | Flutter, Dart |
| Backend | Firebase ücretsiz planı (Authentication, Cloud Firestore) |
| Güvenlik | Firestore Security Rules |
| Platform | Android (geliştirme sırasında Chrome) |

## 🗂️ Veri Modeli

**Ana koleksiyonlar (17):** `users` · `roles` · `offices` · `invitations` · `agents` · `owners` · `customers` · `properties` · `property_features` · `locations` · `appointments` · `appointment_slots` · `offers` · `customer_requests` · `favorites` · `notifications` · `activity_logs`

**Alt koleksiyonlar (6):** `property_images` · `property_private` · `appointment_private` · `offer_private` · `offer_events` · `customer_notes`

Ayrıntılar: [docs/04-database-design.md](docs/04-database-design.md)

## 📱 Ekranlar

31 ekran tasarlandı:

| Grup | Ekranlar |
|---|---|
| Hesap | Açılış · Giriş · Kayıt · Parola sıfırlama · Profil · Ayarlar |
| Genel | Ana sayfa (role göre) · Bildirimler |
| İlan | İlan arama · İlan ayrıntısı · İlan formu · Portföy / Mülklerim · Favoriler |
| Randevu | Randevular · Randevu ayrıntısı · Randevu oluşturma |
| Teklif | Teklifler · Teklif ayrıntısı |
| Müşteri | Müşteriler · Müşteri ayrıntısı · Mal sahipleri |
| Talep | Taleplerim · Talep formu · Talebe uyan ilanlar · İlana uyan talepler |
| Ofis | Ofis bilgileri · Danışmanlar · Danışman ayrıntısı · Gönderilen davetler · Gelen davetler · Raporlar |

Ayrıntılar: [docs/05-ui-ux-guidelines.md](docs/05-ui-ux-guidelines.md)

Her ekranda **loading**, **error** ve **empty state** durumları bulunur.

## 🧭 PDD Yapısı

```
portfoycep-mobile/
├── docs/
│   ├── 00-roadmap.md                      # Aşamalar ve güncel durum
│   ├── 01-project-overview.md             # Amaç, kapsam, roller
│   ├── 02-functional-requirements.md      # Fonksiyonel gereksinimler
│   ├── 03-technical-architecture.md       # Mimari, klasör yapısı, kodlama standartları
│   ├── 04-database-design.md              # Koleksiyonlar, alanlar, ilişkiler
│   ├── 05-ui-ux-guidelines.md             # Ekranlar, navigasyon, tasarım kuralları
│   ├── 06-authentication-authorization.md # Kimlik doğrulama, rol-yetki matrisi
│   ├── 07-implementation-plan.md          # Son modüllerin saatli planı
│   ├── 08-acceptance-check.md             # Kabul senaryoları ve kanıtları
│   ├── design/                            # Tasarım önerileri
│   │
│   ├── modules/                           # Modül bazında gereksinim dokümanları
│   │   ├── 01-account-session.md
│   │   ├── 02-office-invitations.md
│   │   ├── 03-portfolio.md
│   │   ├── 04-search-favorites.md
│   │   ├── 05-appointments-notifications.md
│   │   ├── 06-offers.md
│   │   ├── 07-customers-requests.md
│   │   └── 08-reports.md
│   │
│   └── prompts/                           # Yapay zekâya verilen promptlar (sıralı)
│       ├── README.md                      # Prompt kaydı ve kurallar
│       ├── _template.md                   # Yeni prompt şablonu
│       └── 001-konu.md ...                # Numaralı prompt dosyaları
│
├── lib/
│   ├── core/          # Tema, sabitler, yardımcılar, router
│   ├── models/        # Veri modelleri
│   ├── services/      # Firebase servisleri
│   ├── repositories/  # Veri erişim katmanı
│   ├── providers/     # Durum yönetimi
│   ├── screens/       # Ekranlar
│   └── widgets/       # Ortak bileşenler
│
├── test/              # Birim ve widget testleri
├── rules_test/        # Güvenlik kuralı testleri
├── tool/              # Örnek veri betiği, davet e-postası sunucusu
└── firestore.rules    # Backend yetkilendirme kuralları
```

Geliştirme akışı: **Gereksinim (`docs/`) → Prompt (`docs/prompts/`) → Kod (`lib/`) → Test (`test/`)**. Her modül, kendi prompt dokümanı referans alınarak yapay zekâ ile üretilir; üretilen kod incelenir, test edilir ve mimariyi etkileyen her değişiklikte ilgili dokümanlar güncellenir.

- Prompt kaydı: [docs/prompts/README.md](docs/prompts/README.md)
- Çalışma ve commit kuralları: [CONTRIBUTING.md](CONTRIBUTING.md)

## 🚀 Kurulum

Flutter 3.47.5 gerekir. Firebase ayarları repoda hazırdır, ayrıca yapılandırma istemez.

```bash
git clone https://github.com/temelinho/portfoycep-mobile.git
cd portfoycep-mobile
flutter pub get
flutter run
```

Android paketi: `flutter build apk --release`. Çıktı `build/app/outputs/flutter-apk/app-release.apk` dosyasıdır. Paket deneme anahtarıyla imzalanır; telefona kurulabilir, Google Play'e yüklenemez.

| İş | Komut veya dosya |
|---|---|
| Uygulama testleri | `flutter test` |
| Güvenlik kuralı testleri | GitHub Actions'ta her push ile çalışır |
| Örnek veri | [tool/seed/README.md](tool/seed/README.md) |
| Davet e-postası sunucusu (isteğe bağlı) | [tool/mailer/README.md](tool/mailer/README.md) |

## 📌 Durum

Bütün modüllerin kodu, güvenlik kuralları ve testleri tamamlandı. Gerçek hesapla ve Android cihazda yapılacak denemeler: [docs/08-acceptance-check.md](docs/08-acceptance-check.md). Aşamalar: [docs/00-roadmap.md](docs/00-roadmap.md)

## 👤 Geliştirici

**Muhammet Temel** · [GitHub](https://github.com/temelinho)
