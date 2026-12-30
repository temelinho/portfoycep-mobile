import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/state/result_page.dart';
import 'package:portfoycep/core/state/view_state.dart';
import 'package:portfoycep/providers/paged_list.dart';

void main() {
  late List<Completer<ResultPage<int>>> reads;
  late PagedList<int> list;

  setUp(() {
    reads = [];
    list = PagedList((_) {
      reads.add(Completer());
      return reads.last.future;
    });
  });

  Future<void> answer(int read, List<int> items, {Object? next}) {
    reads[read].complete(ResultPage(items, next: next));
    return pumpEventQueue();
  }

  List<int> items() => (list.state as ViewData<List<int>>).value;

  test('sayfalar art arda eklenir', () async {
    expect(list.state, isA<ViewLoading<List<int>>>());
    await answer(0, [1, 2], next: 'a');
    expect(list.hasMore, isTrue);

    unawaited(list.loadMore());
    unawaited(list.loadMore());
    expect(reads, hasLength(2));
    await answer(1, [3]);
    expect(items(), [1, 2, 3]);
    expect(list.hasMore, isFalse);
  });

  test('boş liste ve ilk okuma hatası ayrı durumlardır', () async {
    await answer(0, []);
    expect(list.state, isA<ViewEmpty<List<int>>>());

    unawaited(list.reload());
    reads[1].completeError(AppException(AppErrorKind.network));
    await pumpEventQueue();
    expect(list.state, isA<ViewError<List<int>>>());
  });

  test('yenileme hatasında ekrandaki kayıtlar kalır', () async {
    await answer(0, [1]);
    final refresh = expectLater(list.refresh(), throwsA(isA<AppException>()));
    reads[1].completeError(AppException(AppErrorKind.network));
    await refresh;
    expect(items(), [1]);
  });

  test('sonraki sayfa okunamazsa yeniden denenir', () async {
    await answer(0, [1], next: 'a');
    unawaited(list.loadMore());
    reads[1].completeError(AppException(AppErrorKind.network));
    await pumpEventQueue();
    expect(list.moreError, isNotNull);
    expect(items(), [1]);

    unawaited(list.loadMore());
    await answer(2, [2]);
    expect(list.moreError, isNull);
    expect(items(), [1, 2]);
  });

  test('yenileme başlayınca eski sayfanın cevabı kullanılmaz', () async {
    await answer(0, [1], next: 'a');
    unawaited(list.loadMore());
    unawaited(list.refresh());
    await answer(2, [9]);
    await answer(1, [2]);
    expect(items(), [9]);
  });
}
