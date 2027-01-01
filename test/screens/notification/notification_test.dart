import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/app_notification.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/session_harness.dart';

/// TS-70.
void main() {
  late SessionHarness harness;
  setUp(() {
    harness = SessionHarness();
    when(() => harness.notifications.markRead(any())).thenAnswer((_) async {});
  });

  AppNotification notificationOf(
    String id, {
    NotificationType type = NotificationType.appointmentApproved,
    bool isRead = false,
  }) => AppNotification(
    id: id,
    type: type,
    sourceId: 'r1',
    subject: 'Merkezde 3+1 daire',
    isRead: isRead,
    createdAt: DateTime.utc(2026, 12, 22, 11),
  );

  Future<void> open(
    WidgetTester tester,
    List<AppNotification> found, {
    int unread = 1,
    UserRole role = UserRole.customer,
  }) async {
    when(() => harness.notifications.list(any(), after: any(named: 'after')))
        .thenAnswer((_) async => ResultPage(found));
    await pumpSignedIn(
      tester,
      harness,
      role: role,
      officeId: role == UserRole.officeOwner ? 'o1' : null,
    );
    harness.unread.add(unread);
    await tester.pumpAndSettle();
  }

  Finder bell(int count) => find.byTooltip(
    count == 0 ? 'Bildirimler' : 'Bildirimler, $count okunmamış',
  );

  testWidgets('FR-NTF-03: zil okunmamış sayısını anında gösterir', (
    tester,
  ) async {
    await open(tester, [], unread: 0);
    expect(bell(0), findsOneWidget);
    harness.unread.add(3);
    await tester.pumpAndSettle();
    expect(bell(3), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('dokununca okunur ve kaydı açılır', (tester) async {
    await open(tester, [notificationOf('n1')]);
    await tester.tap(bell(1));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Okunmadı')), findsWidgets);
    await tester.tap(find.text('Randevunuz onaylandı'));
    await tester.pumpAndSettle();
    verify(() => harness.notifications.markRead('n1')).called(1);
    verify(() => harness.appointments.read('r1')).called(1);
  });

  testWidgets('silinir ve tümü okundu yapılır', (tester) async {
    when(() => harness.notifications.delete('n1')).thenAnswer((_) async {});
    when(() => harness.notifications.markAllRead(any()))
        .thenAnswer((_) async {});
    await open(tester, [notificationOf('n1')]);
    await tester.tap(bell(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tümünü okundu yap'));
    await tester.pumpAndSettle();
    verify(() => harness.notifications.markAllRead(['u1'])).called(1);
    await tester.tap(find.byTooltip('Bildirimi sil'));
    await tester.pumpAndSettle();
    verify(() => harness.notifications.delete('n1')).called(1);
    expect(find.text('Bildirim silindi.'), findsOneWidget);
  });

  testWidgets('K56: ofis yöneticisi ofisin bildirimlerini de okur', (
    tester,
  ) async {
    await open(tester, [
      notificationOf('n1', type: NotificationType.invitationAccepted),
    ], role: UserRole.officeOwner);
    verify(() => harness.notifications.unreadCount(['u1', 'o1'])).called(1);
    await tester.tap(bell(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Davetiniz kabul edildi'));
    await tester.pumpAndSettle();
    expect(find.text('Bildirimler'), findsNothing);
    verify(
      () => harness.invitations.sent(
        'o1',
        isPending: true,
        after: any(named: 'after'),
      ),
    ).called(1);
  });

  testWidgets('boş liste', (tester) async {
    await open(tester, [], unread: 0);
    await tester.tap(bell(0));
    await tester.pumpAndSettle();
    expect(find.text('Yeni bildiriminiz yok.'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.done_all))
          .onPressed,
      isNull,
    );
  });
}
