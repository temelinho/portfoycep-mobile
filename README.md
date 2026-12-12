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
| Backend | Firebase (Authentication, Cloud Firestore, Storage, Cloud Messaging) |
| Güvenlik | Firestore Security Rules |
| Platform | Android |

## 🗂️ Veri Modeli (Planlanan Koleksiyonlar)

`users` · `roles` · `offices` · `agents` · `owners` · `customers` · `properties` · `property_images` · `property_features` · `locations` · `appointments` · `offers` · `customer_requests` · `favorites` · `notifications` · `activity_logs`

Ayrıntılar: `docs/database-design.md`

## 📱 Ekranlar (Planlanan)

Giriş · Kayıt · Ana sayfa · İlan listesi · İlan detayı · İlan ekle/düzenle · Arama ve filtre · Favoriler · Randevularım · Randevu oluştur · Tekliflerim · Teklif detayı · Müşteriler · Müşteri detayı · Bildirimler · Profil · Danışman yönetimi · Raporlar

Her ekranda **loading**, **error** ve **empty state** durumları bulunur.

## 🧭 PDD Yapısı

```
docs/
├── requirements.md        # Gereksinimler
├── database-design.md     # Veritabanı tasarımı
├── roles-permissions.md   # Rol ve yetki matrisi
└── modules/               # Modül dokümanları
prompts/                   # Kodun üretildiği AI promptları (.md)
lib/                       # Flutter kaynak kodu
```

Kod, `docs/` altındaki dokümanlara ve `prompts/` klasöründeki promptlara göre yapay zekâ ile üretilir.

## 🚀 Kurulum

```bash
git clone https://github.com/temelinho/portfoycep-mobile.git
cd portfoycep-mobile
flutter pub get
flutterfire configure
flutter run
```

## 📌 Durum

🚧 Geliştirme aşamasında

## 👤 Geliştirici

**Muhammet Temel** · [GitHub](https://github.com/temelinho)
