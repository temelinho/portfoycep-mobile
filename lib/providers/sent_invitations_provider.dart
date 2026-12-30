import 'package:flutter/foundation.dart';

import '../models/invitation.dart';
import '../repositories/invitation_repository.dart';
import '../services/connectivity_service.dart';
import 'paged_list.dart';
import 'single_operation.dart';

/// Invitations that an office sent (SCR-26).
class SentInvitationsProvider extends ChangeNotifier with SingleOperation {
  SentInvitationsProvider({
    required this._connectivity,
    required this._invitations,
    required this._officeId,
  }) {
    _list = _open();
  }

  final ConnectivityService _connectivity;
  final InvitationRepository _invitations;
  final String _officeId;

  bool _isPending = true;

  /// Whether the waiting invitations are shown, or the ones with a result.
  bool get isPending => _isPending;

  late PagedList<Invitation> _list;
  PagedList<Invitation> get list => _list;

  void show({required bool isPending}) {
    if (isPending == _isPending) return;
    _isPending = isPending;
    _list.dispose();
    _list = _open();
    notify();
  }

  PagedList<Invitation> _open() {
    final isPending = _isPending;
    return PagedList(
      (after) =>
          _invitations.sent(_officeId, isPending: isPending, after: after),
    )..addListener(notify);
  }

  Future<void> cancel(Invitation invitation) =>
      _change(() => _invitations.cancel(invitation.id));

  Future<void> sendAgain(Invitation invitation) {
    final id = _invitations.newId();
    return _change(
      () => _invitations.sendAgain(id: id, invitation: invitation),
    );
  }

  Future<void> _change(Future<void> Function() action) => runOnce(() async {
    await _connectivity.ensureOnline();
    try {
      await action();
    } finally {
      // Also after an error: somebody may have answered in the meantime.
      await _list.reload();
    }
  });

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }
}
