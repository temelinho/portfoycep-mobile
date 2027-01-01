import 'dart:async';

/// What changed. Later modules add their own records.
enum RecordKind {
  property,
  favorite,
  appointment,
  offer,
  customer,
  request,

  /// The home page was opened again: others may have changed anything.
  home,
}

/// Tells open lists and numbers that a record was written on another page, so
/// that they read it again.
class RecordChanges {
  final _changes = StreamController<RecordKind>.broadcast();

  void report(RecordKind kind) {
    if (!_changes.isClosed) _changes.add(kind);
  }

  Stream<RecordKind> of(Set<RecordKind> kinds) =>
      _changes.stream.where(kinds.contains);

  void dispose() => unawaited(_changes.close());
}
