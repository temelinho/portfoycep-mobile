import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/utils/validators.dart';

void main() {
  void check(
    String? Function(String?) validator, {
    required List<String?> valid,
    required List<String?> invalid,
  }) {
    for (final value in valid) {
      expect(validator(value), isNull, reason: 'geçerli olmalı: "$value"');
    }
    for (final value in invalid) {
      expect(validator(value), isNotNull, reason: 'geçersiz olmalı: "$value"');
    }
  }

  void checkLength(String? Function(String?) validator, int min, int max) {
    check(
      validator,
      valid: ['a' * min, 'a' * max, ' ${'a' * max} '],
      invalid: [null, '', ' ' * min, 'a' * (min - 1), 'a' * (max + 1)],
    );
  }

  test('ad soyad 3-60', () => checkLength(Validators.fullName, 3, 60));
  test('başlık 10-80', () => checkLength(Validators.title, 10, 80));
  test('açıklama 20-2000', () {
    checkLength(Validators.description, 20, 2000);
  });
  test('gerekçe 5-500', () => checkLength(Validators.reason, 5, 500));

  test('not boş olabilir, en fazla 500 karakterdir', () {
    check(
      Validators.optionalNote,
      valid: [null, '', 'a' * 500],
      invalid: ['a' * 501],
    );
  });

  test('e-posta', () {
    check(
      Validators.email,
      valid: ['ayse@ornek.com', ' ayse.y@ofis.com.tr '],
      invalid: [null, '', 'ayse', 'ayse@', '@ornek.com', 'a b@ornek.com'],
    );
  });

  test('kişi telefonu 05 ile başlar', () {
    check(
      Validators.personPhone,
      valid: ['05321234567', '0532 123 45 67'],
      invalid: [null, '', '04221234567', '5321234567', '053212345678'],
    );
  });

  test('ofis telefonu 0 ile başlar', () {
    check(
      Validators.officePhone,
      valid: ['04221234567', '05321234567'],
      invalid: [null, '4221234567', '0422123456'],
    );
  });

  test('parola en az 8 karakter, bir harf ve bir rakam', () {
    check(
      Validators.password,
      valid: ['abcdefg1', 'şifreğü1'],
      invalid: [null, 'abcdef1', 'abcdefgh', '12345678'],
    );
  });

  test('tutar 1-1.000.000.000 arası tam sayıdır', () {
    check(
      Validators.price,
      valid: ['1', '4250000', '4.250.000', '1000000000', '1.000.000.000'],
      invalid: [null, '', '0', '1000000001', '12,5', '12.5', '-5', 'abc'],
    );
  });

  test('alan 1-100.000 arasıdır', () {
    check(
      Validators.area,
      valid: ['1', '145', '100000'],
      invalid: ['0', '100001', '12.5'],
    );
  });

  test('fiyat aralığında en düşük, en yüksekten büyük olamaz', () {
    expect(Validators.priceRange(1, 2), isNull);
    expect(Validators.priceRange(2, 2), isNull);
    expect(Validators.priceRange(null, 2), isNull);
    expect(Validators.priceRange(3, 2), isNotNull);
  });
}
