import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/office.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/repositories/user_repository.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  final foundButton = find.widgetWithText(FilledButton, 'Ofis kur');
  final saveButton = find.widgetWithText(FilledButton, 'Kaydet');

  setUp(() => harness = SessionHarness());

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  VoidCallback? onPressed(WidgetTester tester, Finder button) =>
      tester.widget<FilledButton>(button).onPressed;

  Future<void> choose(WidgetTester tester, Key field, String value) async {
    await tester.ensureVisible(find.byKey(field));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(field));
    await tester.pumpAndSettle();
    await tester.tap(find.text(value).last);
    await tester.pumpAndSettle();
  }

  Future<void> openNew(WidgetTester tester) async {
    await pumpSignedIn(tester, harness, accountType: AccountType.officeOwner);
    await tester.ensureVisible(find.text('Ofis kur'));
    await tester.tap(find.text('Ofis kur'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(field('Ofis adı'), ' Yılmaz Emlak ');
    await tester.enterText(field('Telefon'), '04221234567');
    await tester.enterText(field('Adres'), 'İnönü Caddesi No: 1');
    await choose(tester, const ValueKey('city'), 'Malatya');
    await choose(tester, const ValueKey('district-44'), 'Battalgazi');
  }

  void whenFoundChangesRole() {
    when(() => harness.offices.found(any())).thenAnswer((_) async {
      harness.emit(
        UserFound(userOf(ayse, role: UserRole.officeOwner, officeId: 'o1')),
      );
    });
  }

  testWidgets('TS-29: kurulunca ofis sahibi ana sayfası uyarısız açılır', (
    tester,
  ) async {
    whenFoundChangesRole();
    await openNew(tester);
    await fill(tester);
    await tester.tap(foundButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('sonradan bırakılamaz'), findsOneWidget);
    await tester.tap(find.text('Ofisi kur'));
    await tester.pumpAndSettle();

    final sent = verify(() => harness.offices.found(captureAny()))
        .captured
        .single;
    expect(sent, yilmazEmlak);
    expect(find.text('Ofisiniz kuruldu.'), findsOneWidget);
    expect(find.text('Bu sayfaya erişiminiz yok.'), findsNothing);
    expect(find.text('Yılmaz Emlak'), findsOneWidget);
    expect(find.text('Battalgazi, Malatya'), findsOneWidget);
    expect(find.text('Ofis yöneticisi'), findsOneWidget);
    expect(find.text('Ofis kur'), findsNothing);
  });

  testWidgets('onay verilmezse ofis kurulmaz', (tester) async {
    await openNew(tester);
    await fill(tester);
    await tester.tap(foundButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    verifyNever(() => harness.offices.found(any()));
    expect(find.byType(SnackBar), findsNothing);
    expect(onPressed(tester, foundButton), isNotNull);
  });

  testWidgets('eksik form gönderilmez, il değişince ilçe temizlenir', (
    tester,
  ) async {
    await openNew(tester);
    await tester.tap(foundButton);
    await tester.pumpAndSettle();
    expect(find.text('Ofis adı en az 3 karakter olmalı.'), findsOneWidget);
    expect(
      find.text('Telefon 0 ile başlamalı ve 11 haneli olmalı.'),
      findsOneWidget,
    );
    expect(find.text('İl seçin.'), findsOneWidget);
    expect(find.text('Adres en az 10 karakter olmalı.'), findsOneWidget);

    await fill(tester);
    await choose(tester, const ValueKey('city'), 'İstanbul');
    expect(find.text('Battalgazi'), findsNothing);
    await tester.tap(foundButton);
    await tester.pumpAndSettle();
    expect(find.text('İlçe seçin.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('sunucu hatasında yazılanlar korunur', (tester) async {
    when(() => harness.offices.found(any()))
        .thenThrow(AppException(AppErrorKind.network));
    await openNew(tester);
    await fill(tester);
    await tester.tap(foundButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ofisi kur'));
    await tester.pumpAndSettle();
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
    expect(find.text('İnönü Caddesi No: 1'), findsOneWidget);
    expect(find.text('Battalgazi'), findsOneWidget);
  });

  testWidgets('il listesi okunamazsa yeniden denenir', (tester) async {
    when(harness.locations.cities)
        .thenThrow(AppException(AppErrorKind.network));
    await openNew(tester);
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
    expect(field('Ofis adı'), findsNothing);

    when(harness.locations.cities).thenAnswer((_) async => cities);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(field('Ofis adı'), findsOneWidget);
  });

  group('düzenleme', () {
    Future<void> openOffice(WidgetTester tester) async {
      await pumpSignedIn(
        tester,
        harness,
        role: UserRole.officeOwner,
        officeId: 'o1',
      );
      await tester.tap(find.text('Yılmaz Emlak'));
      await tester.pumpAndSettle();
    }

    testWidgets('FR-OFF-02: değişiklik kaydedilir, ana sayfa yenilenir', (
      tester,
    ) async {
      await openOffice(tester);
      expect(find.text('0422 123 45 67'), findsOneWidget);
      expect(find.text('Battalgazi'), findsOneWidget);
      expect(onPressed(tester, saveButton), isNull);

      await tester.enterText(field('Ofis adı'), 'Yeni Emlak');
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();
      final sent =
          verify(() => harness.offices.update(captureAny())).captured.single
              as Office;
      expect(sent.name, 'Yeni Emlak');
      expect(sent.id, 'o1');
      expect(find.text('Ofis bilgileri güncellendi.'), findsOneWidget);
      expect(onPressed(tester, saveButton), isNull);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Yeni Emlak'), findsOneWidget);
    });

    testWidgets('AR-20: bağlantı yokken kaydedilemez', (tester) async {
      await openOffice(tester);
      await tester.enterText(field('Ofis adı'), 'Yeni Emlak');
      harness.online.add(false);
      await tester.pumpAndSettle();
      expect(onPressed(tester, saveButton), isNull);
    });
  });
}
