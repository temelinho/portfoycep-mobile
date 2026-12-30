/// One page of a list (AR-16).
class ResultPage<T> {
  const ResultPage(this.items, {this.next});

  final List<T> items;

  /// Given back to the repository to read the next page. Null on the last one.
  final Object? next;
}
