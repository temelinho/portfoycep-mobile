# Çalışma Kuralları

## Geliştirme sırası

1. Gereksinim `docs/` veya `docs/modules/` altında yazılır.
2. Prompt `docs/prompts/` altında yazılır ve onaylanır.
3. Kod üretilir, okunur ve gerekiyorsa düzeltilir.
4. `flutter analyze` ve `flutter test` çalıştırılır.
5. Prompt dosyasının "Sonuç ve inceleme" bölümü doldurulur.

Mimariyi, veri modelini veya yetkileri etkileyen bir değişiklikte ilgili doküman aynı committe güncellenir.

## Dallar

- Dokümanlar doğrudan `main` dalına eklenir.
- Kod modülleri kendi dalında geliştirilir: `feature/auth`, `feature/property`. Modül bitip testleri geçince `main` dalına birleştirilir.

## Commit mesajları

[Conventional Commits](https://www.conventionalcommits.org/) biçimi kullanılır:

```
tür(kapsam): kısa açıklama

Gerekiyorsa neyin neden değiştiği.

Prompt: P-XXX
```

| Tür | Kullanım |
|---|---|
| `docs` | Doküman ve promptlar |
| `feat` | Yeni özellik |
| `fix` | Hata düzeltme |
| `refactor` | Davranışı değiştirmeyen kod düzenlemesi |
| `test` | Test ekleme veya düzeltme |
| `chore` | Kurulum, bağımlılık, yapılandırma |

Kapsam örnekleri: `prompts`, `auth`, `property`, `appointment`, `offer`, `rules`.

### Kurallar

- Bir commit tek bir iş yapar. İlgisiz değişiklikler ayrı commit olur.
- Başlık Türkçedir, en fazla 72 karakterdir ve sonunda nokta yoktur.
- Prompt ile üretilen her commit `Prompt: P-XXX` satırını taşır.
- Kod modüllerinde prompt, koddan önceki ayrı bir commitle eklenir.
- `flutter analyze` hatası veren veya testleri geçmeyen kod `main` dalına gönderilmez.
- Parola, servis hesabı anahtarı ve imza dosyası commit edilmez.

### Örnek

```
docs(prompts): randevu modülü promptunu ekle

Prompt: P-012
```

```
feat(appointment): randevu oluşturma ekranını ekle

Aynı danışmana çakışan saatte randevu verilmesi engellendi.

Prompt: P-012
```
