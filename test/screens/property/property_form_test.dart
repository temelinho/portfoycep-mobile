import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/router/app_routes.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/property.dart';
import 'package:portfoycep/models/property_details.dart';
import 'package:portfoycep/models/property_photo.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

/// TS-54: SCR-08.
void main() {
  late SessionHarness harness;
  setUp(() => harness = SessionHarness());

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder button(String label) => find.widgetWithText(FilledButton, label);
  final image = Uint8List.fromList([1]);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, Finder field, String item) async {
    await tap(tester, field);
    await tester.tap(find.text(item).last);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, [String? path]) async {
    when(() => harness.owners.list(any(), after: any(named: 'after')))
        .thenAnswer((_) async => ResultPage([ownerOf('w1')]));
    final router = await pumpSignedIn(
      tester,
      harness,
      role: UserRole.agent,
      officeId: 'o1',
    );
    router.push(path ?? AppRoutes.newProperty).ignore();
    await tester.pumpAndSettle();
  }

  Future<void> fillBasics(WidgetTester tester) async {
    await tester.enterText(field('Başlık'), 'Merkezde 3+1 daire');
    await tester.enterText(field('Fiyat'), '4250000');
    await choose(tester, find.byKey(const ValueKey('city')), 'Malatya');
    await choose(
      tester,
      find.byKey(const ValueKey('district-44')),
      'Battalgazi',
    );
    await tap(tester, find.byIcon(Icons.key_outlined));
    await tester.tap(find.text('Hasan Kaya'));
    await tester.pumpAndSettle();
    await tap(tester, button('Devam et'));
  }

  Future<void> fillMore(WidgetTester tester) async {
    await tester.enterText(field('Alan'), '145');
    await choose(tester, find.byType(DropdownButtonFormField<String>), '3+1');
    await tester.enterText(
      field('Açıklama'),
      'Çarşıya yakın, geniş ve aydınlık daire.',
    );
    await tap(tester, find.text('Asansör'));
    await tester.ensureVisible(field('Açık adres'));
    await tester.enterText(field('Açık adres'), 'Niyazi Mahallesi No: 5');
    await tap(tester, button('Taslağı kaydet'));
  }

  void whenPicked(List<Uint8List> images) {
    when(
      () => harness.images.pickMany(
        fromCamera: any(named: 'fromCamera'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => images);
    when(
      () => harness.images.shrink(
        any(),
        maxBytes: any(named: 'maxBytes'),
        size: any(named: 'size'),
      ),
    ).thenAnswer((_) async => image);
  }

  testWidgets('üç adım: taslak, fotoğraf, yayın', (tester) async {
    await open(tester);
    await tap(tester, button('Devam et'));
    expect(find.text('Başlık en az 10 karakter olmalı.'), findsOneWidget);
    expect(find.text('Mal sahibi seçin.'), findsOneWidget);

    await fillBasics(tester);
    expect(find.text('Adım 2/3 · Ayrıntılar'), findsOneWidget);
    await fillMore(tester);
    final saved = verify(
      () => harness.properties.create(
        id: '10000001',
        agent: any(named: 'agent'),
        content: captureAny(named: 'content'),
        details: captureAny(named: 'details'),
      ),
    ).captured;
    final content = saved.first as PropertyContent;
    expect(content.toMap(), contentOf().toMap());
    final details = saved.last as PropertyDetails;
    expect(details.address, 'Niyazi Mahallesi No: 5');
    expect(details.ownerName, 'Hasan Kaya');
    expect(details.internalNote, isNull);

    // AC-04
    expect(find.text('Adım 3/3 · Fotoğraflar'), findsOneWidget);
    expect(tester.widget<FilledButton>(button('Yayına al')).onPressed, isNull);
    expect(
      find.text('Yayına almak için en az bir fotoğraf ekleyin.'),
      findsOneWidget,
    );

    whenPicked([image]);
    await tap(tester, find.text('Fotoğraf seç'));
    verify(
      () => harness.photos.add(
        '10000001',
        any(that: isA<PropertyPhoto>().having((p) => p.id, 'id', '0')),
        others: any(named: 'others'),
        coverThumb: image,
      ),
    ).called(1);

    when(() => harness.properties.read('10000001')).thenAnswer(
      (_) async => propertyOf('10000001', status: PropertyStatus.draft),
    );
    await tap(tester, button('Yayına al'));
    verify(
      () => harness.properties.changeStatus(
        any(),
        PropertyStatus.published,
        actor: any(named: 'actor'),
        note: null,
      ),
    ).called(1);
    expect(find.text('İlan yayına alındı.'), findsOneWidget);
    expect(find.text('İlan no 10000001'), findsOneWidget);
  });

  testWidgets('arsada oda sayısı sorulmaz', (tester) async {
    await open(tester);
    await choose(
      tester,
      find.byType(DropdownButtonFormField<PropertyType>),
      'Arsa',
    );
    await fillBasics(tester);
    expect(find.text('Oda sayısı'), findsNothing);
  });

  testWidgets('kaydedilmeden çıkışta uyarı verilir', (tester) async {
    await open(tester);
    await tester.enterText(field('Başlık'), 'Merkezde');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      find.text('Girdiğiniz bilgiler kaydedilmedi. Çıkarsanız silinecek.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('Merkezde'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(button('Çık'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
  });

  testWidgets('kayıt hatasında bilgiler formda kalır', (tester) async {
    await open(tester);
    await fillBasics(tester);
    when(
      () => harness.properties.create(
        id: any(named: 'id'),
        agent: any(named: 'agent'),
        content: any(named: 'content'),
        details: any(named: 'details'),
      ),
    ).thenThrow(AppException(AppErrorKind.network));
    await fillMore(tester);
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
    expect(find.text('Niyazi Mahallesi No: 5'), findsOneWidget);
  });

  testWidgets('yüklenemeyen fotoğraf tek başına yeniden denenir', (
    tester,
  ) async {
    await open(tester, AppRoutes.editPropertyPath('10000001'));
    await tap(tester, button('Devam et'));
    whenPicked([image, image]);
    var tries = 0;
    when(
      () => harness.photos.add(
        any(),
        any(),
        others: any(named: 'others'),
        coverThumb: any(named: 'coverThumb'),
      ),
    ).thenAnswer((_) async {
      if (++tries == 1) throw AppException(AppErrorKind.network);
    });
    await tap(tester, button('Kaydet'));
    await tap(tester, find.text('Fotoğraf seç'));
    expect(find.text('Kapak'), findsOneWidget);
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);

    await tap(tester, find.byTooltip('Tekrar dene'));
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsNothing);
    expect(find.text('2. fotoğraf'), findsOneWidget);
    expect(tries, 3);
  });

  testWidgets('yayındaki ilanda mal sahibi değişmez, son fotoğraf silinmez', (
    tester,
  ) async {
    when(() => harness.photos.all('10000001'))
        .thenAnswer((_) async => [PropertyPhoto(id: '0', data: image)]);
    await open(tester, AppRoutes.editPropertyPath('10000001'));
    await tap(tester, find.text('Hasan Kaya'));
    expect(find.text('Mal sahibi seç'), findsNothing);

    await tap(tester, button('Devam et'));
    await tap(tester, button('Kaydet'));
    await tap(tester, find.byTooltip('1. fotoğrafın işlemleri'));
    expect(find.text('Sil'), findsNothing);
  });

  testWidgets('FR-PRP-03: kapak değiştirilir', (tester) async {
    final photos = [
      for (final id in ['0', '1']) PropertyPhoto(id: id, data: image),
    ];
    when(() => harness.photos.all('10000001')).thenAnswer((_) async => photos);
    whenPicked([]);
    await open(tester, AppRoutes.editPropertyPath('10000001'));
    await tap(tester, button('Devam et'));
    await tap(tester, button('Kaydet'));
    await tap(tester, find.byTooltip('2. fotoğrafın işlemleri'));
    await tap(tester, find.text('Kapak yap'));
    final order =
        verify(
              () => harness.photos.arrange(
                '10000001',
                captureAny(),
                removed: null,
                coverThumb: image,
              ),
            ).captured.single
            as List<PropertyPhoto>;
    expect(order.map((photo) => photo.id), ['1', '0']);
  });
}
