import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/errors/error_mapper.dart';
import '../core/state/result_page.dart';

extension PagedQuery on Query<Map<String, dynamic>> {
  static const _pageSize = 20;

  /// Reads the 20 documents that follow [after] (AR-16).
  Future<ResultPage<T>> page<T>(
    Object? after,
    T Function(String id, Map<String, dynamic> data) parse,
  ) => guard(() async {
    final rest = after is DocumentSnapshot ? startAfterDocument(after) : this;
    final docs = (await rest.limit(_pageSize).get()).docs;
    return ResultPage([
      for (final document in docs) parse(document.id, document.data()),
    ], next: docs.length < _pageSize ? null : docs.last);
  });
}
