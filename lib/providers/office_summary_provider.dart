import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/user_role.dart';
import '../repositories/agent_repository.dart';
import '../repositories/invitation_repository.dart';
import 'session_state.dart';

@immutable
class OfficeSummary {
  const OfficeSummary({required this.agents, required this.pendingInvitations});

  final int agents;
  final int pendingInvitations;
}

/// Numbers on the home page of an office owner. Counted by the server, so
/// the records are not downloaded.
class OfficeSummaryProvider extends ChangeNotifier {
  OfficeSummaryProvider({required this._agents, required this._invitations});

  final AgentRepository _agents;
  final InvitationRepository _invitations;

  String? _officeId;
  bool _isDisposed = false;

  ViewState<OfficeSummary> _state = const ViewLoading();
  ViewState<OfficeSummary> get state => _state;

  /// Only office owners have a summary.
  void follow(SessionState session) {
    final id = switch (session) {
      SessionSignedIn(:final user) when user.role == UserRole.officeOwner =>
        user.officeId,
      _ => null,
    };
    if (id == _officeId) return;
    _officeId = id;
    _state = const ViewLoading();
    unawaited(reload());
  }

  /// Counts again whenever the home page is opened. The old numbers stay on
  /// the screen meanwhile.
  Future<void> reload() async {
    final id = _officeId;
    if (id == null) return;
    ViewState<OfficeSummary> result;
    try {
      final (agents, invitations) = await (
        _agents.countActive(id),
        _invitations.countPending(id),
      ).wait;
      result = ViewData(
        OfficeSummary(agents: agents, pendingInvitations: invitations),
      );
    } on ParallelWaitError<Object?, (AsyncError?, AsyncError?)> catch (error) {
      final (first, second) = error.errors;
      result = ViewError((first ?? second)!.error as AppException);
    }
    if (_isDisposed || id != _officeId) return;
    _state = result;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
