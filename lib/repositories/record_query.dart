import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';
import '../models/record_scope.dart';
import 'paged_query.dart';

typedef NarrowQuery = Query<Map<String, dynamic>> Function(
  Query<Map<String, dynamic>> query,
);

extension RecordQuery on CollectionReference<Map<String, dynamic>> {
  /// Records of [scope], read page by page. [keep] leaves some of them out, so
  /// this reads on until a page is full (K48). A property owner with several
  /// records gets the first 50 of each together, sorted by [compare].
  Future<ResultPage<T>> pageOf<T>(
    RecordScope scope, {
    required Object? after,
    required NarrowQuery narrow,
    required T Function(String id, Map<String, dynamic> data) parse,
    required Comparator<T> compare,
    bool Function(T record)? keep,
  }) async {
    final queries = [
      for (final conditions in scope.queries) narrow(matching(conditions)),
    ];
    if (queries.length != 1) {
      final found = await guard(
        () => Future.wait([for (final query in queries) query.limit(50).get()]),
      );
      final records = [
        for (final result in found)
          for (final document in result.docs)
            parse(document.id, document.data()),
      ];
      return ResultPage(
        [
          for (final record in records)
            if (keep?.call(record) ?? true) record,
        ]..sort(compare),
      );
    }
    final found = <T>[];
    Object? next = after;
    do {
      final page = await queries.single.page(next, parse);
      found.addAll(
        keep == null ? page.items : page.items.where((item) => keep(item)),
      );
      next = page.next;
    } while (next != null && found.length < 20);
    return ResultPage(found, next: next);
  }

  Query<Map<String, dynamic>> matching(Map<String, String> conditions) {
    Query<Map<String, dynamic>> query = this;
    for (final MapEntry(:key, :value) in conditions.entries) {
      query = query.where(key, isEqualTo: value);
    }
    return query;
  }
}
