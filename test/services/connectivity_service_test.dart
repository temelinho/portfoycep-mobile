import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/services/connectivity_service.dart';

class _MockConnectivity extends Mock implements Connectivity {}

void main() {
  late _MockConnectivity connectivity;
  late ConnectivityService service;

  setUp(() {
    connectivity = _MockConnectivity();
    service = ConnectivityService(connectivity);
  });

  test('AR-20: bağlantı yokken yazma başlatılmaz', () async {
    when(connectivity.checkConnectivity)
        .thenAnswer((_) async => [ConnectivityResult.none]);
    await expectLater(
      service.ensureOnline(),
      throwsA(
        isA<AppException>().having((e) => e.kind, 'kind', AppErrorKind.network),
      ),
    );

    when(connectivity.checkConnectivity)
        .thenAnswer((_) async => [ConnectivityResult.wifi]);
    await expectLater(service.ensureOnline(), completes);
  });

  test('yalnızca gerçek değişiklik bildirilir', () {
    when(() => connectivity.onConnectivityChanged).thenAnswer(
      (_) => Stream.fromIterable([
        [ConnectivityResult.wifi],
        [ConnectivityResult.mobile, ConnectivityResult.vpn],
        [ConnectivityResult.none],
        [ConnectivityResult.wifi],
      ]),
    );
    expect(service.onlineChanges, emitsInOrder([true, false, true, emitsDone]));
  });
}
