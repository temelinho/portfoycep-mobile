import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/state/view_state.dart';
import 'package:portfoycep/core/theme/app_theme.dart';
import 'package:portfoycep/core/theme/status_colors.dart';
import 'package:portfoycep/widgets/confirm_dialog.dart';
import 'package:portfoycep/widgets/offline_banner.dart';
import 'package:portfoycep/widgets/state_view.dart';
import 'package:portfoycep/widgets/status_chip.dart';

/// Smallest supported screen with enlarged text (NFR-06).
Future<void> pumpSmall(WidgetTester tester, Widget child) async {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: app!,
      ),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('StateView (NFR-02)', () {
    var retries = 0;
    var emptyActions = 0;

    Widget view(ViewState<String> state) => StateView<String>(
      state: state,
      builder: (_, value) => Text(value),
      onRetry: () => retries++,
      emptyMessage: 'Henüz ilanınız yok.',
      emptyActionLabel: 'İlan ekle',
      onEmptyAction: () => emptyActions++,
    );

    setUp(() {
      retries = 0;
      emptyActions = 0;
    });

    testWidgets('yükleniyor', (tester) async {
      await pumpSmall(tester, view(const ViewLoading()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('boş durum düğmesi çalışır', (tester) async {
      await pumpSmall(tester, view(const ViewEmpty()));
      expect(find.text('Henüz ilanınız yok.'), findsOneWidget);
      await tester.tap(find.text('İlan ekle'));
      expect(emptyActions, 1);
    });

    testWidgets('hata mesajı ve Tekrar dene çalışır', (tester) async {
      await pumpSmall(
        tester,
        view(ViewError(AppException(AppErrorKind.network))),
      );
      expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);
      await tester.tap(find.text('Tekrar dene'));
      expect(retries, 1);
    });

    testWidgets('veri', (tester) async {
      await pumpSmall(tester, view(const ViewData('içerik')));
      expect(find.text('içerik'), findsOneWidget);
    });
  });

  testWidgets('StatusChip her durumda simge ve metin gösterir', (tester) async {
    await pumpSmall(
      tester,
      Column(
        children: [
          for (final tone in StatusTone.values)
            StatusChip(tone: tone, label: 'Durum ${tone.name}'),
        ],
      ),
    );
    for (final tone in StatusTone.values) {
      expect(find.byIcon(tone.icon), findsOneWidget);
      expect(find.text('Durum ${tone.name}'), findsOneWidget);
    }
  });

  testWidgets('uzun durum metni dar alanda taşmaz', (tester) async {
    await pumpSmall(
      tester,
      const SizedBox(
        width: 120,
        child: StatusChip(
          tone: StatusTone.pending,
          label: 'Danışmanın son onayı bekleniyor',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('OfflineBanner dar ekranda taşmaz', (tester) async {
    await pumpSmall(tester, const Column(children: [OfflineBanner()]));
    expect(find.textContaining('İnternet bağlantısı yok'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('ConfirmDialog (NFR-08)', () {
    Future<bool?> open(WidgetTester tester, String? tapLabel) async {
      bool? result;
      await pumpSmall(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await ConfirmDialog.show(
              context,
              title: 'Teklifi kabul et',
              message:
                  'İlan satıldı olacak, diğer 3 teklif reddedilecek ve '
                  '2 randevu iptal edilecek.',
              confirmLabel: 'Teklifi kabul et',
              isDestructive: true,
            ),
            child: const Text('aç'),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      if (tapLabel == null) {
        await tester.tapAt(const Offset(5, 5));
      } else {
        // The title can repeat the button label; the button comes last.
        await tester.tap(find.text(tapLabel).last);
      }
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('onaylanınca true döner', (tester) async {
      expect(await open(tester, 'Teklifi kabul et'), isTrue);
    });

    testWidgets('vazgeçince veya dışına dokununca false döner', (tester) async {
      expect(await open(tester, 'Vazgeç'), isFalse);
      expect(await open(tester, null), isFalse);
    });
  });
}
