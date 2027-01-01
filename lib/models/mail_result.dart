/// What happened to the e-mail of a new invitation (K36). The invitation
/// itself exists in every case (K37).
enum MailResult {
  sent,
  failed,

  /// This build of the app has no mail server.
  disabled,
}
