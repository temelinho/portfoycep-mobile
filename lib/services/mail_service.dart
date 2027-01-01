import 'package:http/http.dart' as http;

import '../models/mail_result.dart';

/// Asks the local mail server (`tool/mailer`) to write to an invited person.
class MailService {
  MailService(this._client, {required this.server, required this._readToken});

  final http.Client _client;

  /// Null when the app was built without `MAIL_SERVER_URL`.
  final Uri? server;

  /// The server reads the invitation with the rights of this user.
  final Future<String> Function() _readToken;

  static const _timeout = Duration(seconds: 10);

  bool get isEnabled => server != null;

  /// Never throws: an invitation is valid without its e-mail (K37).
  Future<MailResult> sendInvitation(String id) async {
    final server = this.server;
    if (server == null) return MailResult.disabled;
    try {
      return await _send(server.resolve('/invitations/$id/email'))
          .timeout(_timeout);
    } on Exception {
      return MailResult.failed;
    }
  }

  Future<MailResult> _send(Uri address) async {
    final response = await _client.post(
      address,
      headers: {'Authorization': 'Bearer ${await _readToken()}'},
    );
    return response.statusCode == 204 ? MailResult.sent : MailResult.failed;
  }
}
