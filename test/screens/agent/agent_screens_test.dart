import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/models/agent.dart';
import 'package:portfoycep/models/user_role.dart';

import '../../support/app_tester.dart';
import '../../support/sample_data.dart';
import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  final removeButton = find.widgetWithText(FilledButton, 'Ofisten çıkar');

  setUp(() => harness = SessionHarness());

  void whenAgents(List<Agent> agents) {
    when(() => harness.agents.active('o1', after: any(named: 'after')))
        .thenAnswer((_) async => ResultPage(agents));
    for (final agent in agents) {
      when(() => harness.agents.read(agent.id)).thenAnswer((_) async => agent);
    }
  }

  Future<void> openList(WidgetTester tester) async {
    await pumpSignedIn(
      tester,
      harness,
      role: UserRole.officeOwner,
      officeId: 'o1',
    );
    await tester.tap(find.text('Danışmanlar'));
    await tester.pumpAndSettle();
  }

  Future<void> openDetail(WidgetTester tester, Agent agent) async {
    whenAgents([agent]);
    await openList(tester);
    await tester.tap(find.text(agent.fullName));
    await tester.pumpAndSettle();
  }

  VoidCallback? onRemove(WidgetTester tester) =>
      tester.widget<FilledButton>(removeButton).onPressed;

  testWidgets('FR-OFF-06: danışmanlar listelenir, ayrıntısı açılır', (
    tester,
  ) async {
    whenAgents([agentOf('a1', openPropertyCount: 2)]);
    when(() => harness.invitations.agentEmail(officeId: 'o1', agentId: 'a1'))
        .thenAnswer((_) async => 'ali@example.com');
    await openList(tester);
    expect(find.text('Ali Demir'), findsOneWidget);
    expect(find.text('2 açık ilan'), findsOneWidget);

    await tester.tap(find.text('Ali Demir'));
    await tester.pumpAndSettle();
    expect(find.text('0532 123 45 67'), findsOneWidget);
    expect(find.text('22 Aralık 2026 Salı'), findsOneWidget);
    expect(find.text('ali@example.com'), findsOneWidget);
  });

  testWidgets('TS-36: boş liste davete, hata yeniden denemeye götürür', (
    tester,
  ) async {
    await openList(tester);
    expect(find.text('Ofisinizde henüz danışman yok.'), findsOneWidget);
    await tester.tap(find.text('Danışman davet et'));
    await tester.pumpAndSettle();
    expect(find.text('Davet gönder'), findsWidgets);
    await tester.tapAt(const Offset(180, 20));
    await tester.pumpAndSettle();

    when(() => harness.agents.active('o1', after: any(named: 'after')))
        .thenThrow(AppException(AppErrorKind.network));
    await tester.tap(find.byTooltip('Yenile'));
    await tester.pumpAndSettle();
    expect(find.text('İnternet bağlantısı kurulamadı.'), findsOneWidget);

    whenAgents([agentOf('a1')]);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Ali Demir'), findsOneWidget);
  });

  testWidgets('K40: davetler ikinci sekmededir, liste yeniden okunmaz', (
    tester,
  ) async {
    whenAgents([agentOf('a1')]);
    when(() => harness.agents.countActive('o1')).thenAnswer((_) async => 7);
    when(() => harness.invitations.countPending('o1'))
        .thenAnswer((_) async => 5);
    await openList(tester);
    await tester.tap(find.text('Davetler 5'));
    await tester.pumpAndSettle();
    expect(find.text('Bekleyen davet yok.'), findsOneWidget);
    expect(find.text('Ali Demir'), findsNothing);

    await tester.ensureVisible(find.text('Aktif 7'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aktif 7'));
    await tester.pumpAndSettle();
    expect(find.text('Ali Demir'), findsOneWidget);
    verify(() => harness.agents.active('o1', after: any(named: 'after')))
        .called(1);
  });

  testWidgets('FR-OFF-07: danışman onayla çıkarılır, liste yenilenir', (
    tester,
  ) async {
    final agent = agentOf('a1');
    when(() => harness.agents.remove(agent)).thenAnswer((_) async {});
    await openDetail(tester, agent);
    await tester.ensureVisible(removeButton);
    await tester.tap(removeButton);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Ali Demir ofisinizden çıkarılacak ve ofis kayıtlarına erişimi hemen '
        'kesilecek.',
      ),
      findsOneWidget,
    );
    whenAgents([]);
    await tester.tap(removeButton.last);
    await tester.pumpAndSettle();
    verify(() => harness.agents.remove(agent)).called(1);
    expect(find.text('Ali Demir ofisinizden çıkarıldı.'), findsOneWidget);
    expect(find.text('Ofisinizde henüz danışman yok.'), findsOneWidget);
  });

  testWidgets('TS-34: açık ilanı olan danışman çıkarılamaz (AC-12)', (
    tester,
  ) async {
    await openDetail(tester, agentOf('a1', openPropertyCount: 3));
    expect(onRemove(tester), isNull);
    expect(
      find.text('Önce 3 ilanını başka bir danışmana devredin.'),
      findsOneWidget,
    );
  });

  testWidgets('bu arada değişen danışman yeniden okunur', (tester) async {
    final agent = agentOf('a1');
    when(() => harness.agents.remove(agent)).thenAnswer((_) async {
      whenAgents([agentOf('a1', status: AgentStatus.left)]);
      throw AppException.rule('Bu danışman artık ofisinizde değil.');
    });
    await openDetail(tester, agent);
    await tester.ensureVisible(removeButton);
    await tester.tap(removeButton);
    await tester.pumpAndSettle();
    await tester.tap(removeButton.last);
    await tester.pumpAndSettle();
    expect(find.text('Bu danışman artık ofisinizde değil.'), findsOneWidget);
    expect(find.text('Bu danışman ofisinizde değil.'), findsOneWidget);
    expect(removeButton, findsNothing);
  });

  testWidgets('NFR-05: çevrimdışıyken çıkarılamaz', (tester) async {
    await openDetail(tester, agentOf('a1'));
    expect(onRemove(tester), isNotNull);
    harness.online.add(false);
    await tester.pumpAndSettle();
    expect(onRemove(tester), isNull);
  });
}
