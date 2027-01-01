import '../constants/limits.dart';
import 'formatters.dart';

/// Form validators. They return a Turkish message, or null when valid.
abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _personPhone = RegExp(r'^05\d{9}$');
  static final _officePhone = RegExp(r'^0\d{10}$');
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _digit = RegExp(r'\d');

  static String? fullName(String? value) =>
      _length(value, 'Ad soyad', Limits.fullNameMin, Limits.fullNameMax);

  static String? officeName(String? value) =>
      _length(value, 'Ofis adı', Limits.officeNameMin, Limits.officeNameMax);

  static String? officeAddress(String? value) =>
      _length(value, 'Adres', Limits.officeAddressMin, Limits.officeAddressMax);

  static String? title(String? value) =>
      _length(value, 'Başlık', Limits.titleMin, Limits.titleMax);

  static String? description(String? value) =>
      _length(value, 'Açıklama', Limits.descriptionMin, Limits.descriptionMax);

  static String? reason(String? value) =>
      _length(value, 'Gerekçe', Limits.reasonMin, Limits.noteMax);

  static String? optionalNote(String? value) =>
      _length(value, 'Not', 0, Limits.noteMax);

  static String? note(String? value) =>
      _length(value, 'Not', 1, Limits.noteMax);

  static String? email(String? value) => _email.hasMatch(_clean(value))
      ? null
      : 'Geçerli bir e-posta adresi yazın.';

  static String? personPhone(String? value) =>
      _personPhone.hasMatch(Formatters.digitsOf(value ?? ''))
      ? null
      : 'Telefon 05 ile başlamalı ve 11 haneli olmalı.';

  static String? officePhone(String? value) =>
      _officePhone.hasMatch(Formatters.digitsOf(value ?? ''))
      ? null
      : 'Telefon 0 ile başlamalı ve 11 haneli olmalı.';

  static String? password(String? value) {
    final text = value ?? '';
    if (text.length < Limits.passwordMin) {
      return 'Parola en az ${Limits.passwordMin} karakter olmalı.';
    }
    if (!_letter.hasMatch(text) || !_digit.hasMatch(text)) {
      return 'Parolada en az bir harf ve bir rakam olmalı.';
    }
    return null;
  }

  static String? price(String? value) =>
      _wholeNumber(value, 'Tutar', Limits.priceMax, 'TL');

  static String? area(String? value) =>
      _wholeNumber(value, 'Alan', Limits.areaMax, 'm²');

  static String? priceRange(int? min, int? max) =>
      min != null && max != null && min > max
      ? 'En düşük fiyat, en yüksek fiyattan büyük olamaz.'
      : null;

  static String? _length(String? value, String label, int min, int max) {
    final length = _clean(value).length;
    if (length < min) return '$label en az $min karakter olmalı.';
    if (length > max) return '$label en fazla $max karakter olmalı.';
    return null;
  }

  /// Accepts plain digits or Turkish grouping, such as `4.250.000`.
  static String? _wholeNumber(
    String? value,
    String label,
    int max,
    String unit,
  ) {
    final text = _clean(value);
    final isWhole = RegExp(r'^(\d+|\d{1,3}(\.\d{3})+)$').hasMatch(text);
    final number = isWhole ? int.tryParse(text.replaceAll('.', '')) : null;
    if (number == null) return '$label tam sayı olarak yazılmalı.';
    if (number < 1 || number > max) {
      return '$label 1 ile ${Formatters.grouped(max)} $unit arasında olmalı.';
    }
    return null;
  }

  static String _clean(String? value) => (value ?? '').trim();
}
