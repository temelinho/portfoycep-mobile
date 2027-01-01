import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/mail_result.dart';
import 'package:portfoycep/services/mail_service.dart';

void main() {
  final server = Uri.parse('http://127.0.0.1:5700');

  MailService service(
    Future<http.Response> Function(http.Request request) answer, {
    Uri? address,
    Future<String> Function()? readToken,
  }) => MailService(
    MockClient(answer),
    server: address,
    readToken: readToken ?? () async => 'anahtar',
  );

  test('TS-44: davetin kimliğini ve oturum anahtarını gönderir', () async {
    late http.Request sent;
    final mail = service((request) async {
      sent = request;
      return http.Response('', 204);
    }, address: server);

    expect(await mail.sendInvitation('i1'), MailResult.sent);
    expect(sent.method, 'POST');
    expect('${sent.url}', 'http://127.0.0.1:5700/invitations/i1/email');
    expect(sent.headers['Authorization'], 'Bearer anahtar');
    expect(sent.body, isEmpty);
  });

  test('TS-44: sunucu kapalıysa veya reddederse hata fırlatmaz', () async {
    final closed = service(
      (_) => throw http.ClientException('kapalı'),
      address: server,
    );
    expect(await closed.sendInvitation('i1'), MailResult.failed);

    for (final status in [401, 403, 409, 502]) {
      final refusing = service(
        (_) async => http.Response('{}', status),
        address: server,
      );
      expect(await refusing.sendInvitation('i1'), MailResult.failed);
    }
  });

  test('oturum anahtarı alınamazsa e-posta gitmemiş sayılır', () async {
    final mail = service(
      (_) async => http.Response('', 204),
      address: server,
      readToken: () => throw AppException(AppErrorKind.network),
    );
    expect(await mail.sendInvitation('i1'), MailResult.failed);
  });

  testWidgets('TS-44: yanıt gelmezse 10 saniye sonra vazgeçer', (tester) async {
    final mail = service(
      (_) => Completer<http.Response>().future,
      address: server,
    );
    MailResult? result;
    unawaited(mail.sendInvitation('i1').then((value) => result = value));
    await tester.pump(const Duration(seconds: 9));
    expect(result, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(result, MailResult.failed);
  });

  test('sunucu adresi yoksa istek atılmaz', () async {
    final mail = service((_) => fail('İstek atılmamalıydı.'));
    expect(mail.isEnabled, isFalse);
    expect(await mail.sendInvitation('i1'), MailResult.disabled);
  });
}
