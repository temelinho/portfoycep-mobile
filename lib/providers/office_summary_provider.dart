import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../repositories/invitation_repository.dart';

@immutable
class OfficeSummary {
  const OfficeSummary({required this.pendingInvitations});

  final int pendingInvitations;
}

/// Numbers on the home page of an office owner. Counted by the server, so
/// the records are not downloaded.
class OfficeSummaryProvider extends ChangeNotifier {
  OfficeSummaryProvider({required this._invitations, required this._officeId}) {
    unawaited(reload());
  }

  final InvitationRepository _invitations;
  final String _officeId;
  bool _isDisposed = false;

  ViewState<OfficeSummary> _state = const ViewLoading();
  ViewState<OfficeSummary> get state => _state;

  /// The old numbers stay on the screen meanwhile.
  Future<void> reload() async {
    ViewState<OfficeSummary> result;
    try {
      result = ViewData(
        OfficeSummary(
          pendingInvitations: await _invitations.countPending(_officeId),
        ),
      );
    } on AppException catch (error) {
      result = ViewError(error);
    }
    if (_isDisposed) return;
    _state = result;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
