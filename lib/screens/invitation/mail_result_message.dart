import '../../models/mail_result.dart';

extension MailResultMessage on MailResult {
  /// [fallback] is shown by a build that sends no e-mail.
  String message({required String fallback}) => switch (this) {
    MailResult.sent => 'Davet gönderildi, e-posta iletildi.',
    MailResult.failed =>
      'Davet oluşturuldu ama e-posta gönderilemedi. Kendisine haber verin.',
    MailResult.disabled => fallback,
  };
}
