enum AppErrorKind {
  permissionDenied('Bu işlem için yetkiniz yok.'),
  network('İnternet bağlantısı kurulamadı.'),
  notFound('Kayıt bulunamadı veya silinmiş.'),
  busy('Sistem şu anda yoğun, daha sonra tekrar deneyin.'),
  invalidCredential('E-posta veya parola hatalı.'),
  emailInUse('Bu e-posta ile kayıtlı bir hesap var.'),
  tooManyRequests('Çok fazla deneme yapıldı, biraz bekleyin.'),
  invalidEmail('Geçerli bir e-posta adresi yazın.'),
  weakPassword(
    'Parola en az 8 karakter olmalı, bir harf ve bir rakam içermeli.',
  ),
  accountDisabled('Bu hesap kapatılmış.'),
  businessRule('Bu işlem şu anda yapılamıyor.'),
  unknown('Beklenmeyen bir hata oluştu.');

  const AppErrorKind(this.defaultMessage);

  final String defaultMessage;
}

/// The only error type that leaves repositories and services (AR-14).
class AppException implements Exception {
  AppException(this.kind, {String? message, this.code})
    : message = message ?? kind.defaultMessage;

  /// A violated business rule, explained in Turkish for the user.
  AppException.rule(String message)
    : this(AppErrorKind.businessRule, message: message);

  final AppErrorKind kind;

  /// Text that can be shown to the user as is.
  final String message;

  /// Original error code, for debug logs only (AR-15).
  final String? code;

  @override
  String toString() => 'AppException(${kind.name}, code: $code)';
}
