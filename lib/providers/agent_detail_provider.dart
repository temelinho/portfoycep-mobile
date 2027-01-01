import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/agent.dart';
import '../repositories/agent_repository.dart';
import '../repositories/invitation_repository.dart';
import '../services/connectivity_service.dart';
import 'record_changes.dart';
import 'single_operation.dart';

/// One agent, and their removal from the office (SCR-25).
class AgentDetailProvider extends ChangeNotifier with SingleOperation {
  AgentDetailProvider({
    required this._agents,
    required this._invitations,
    required this._connectivity,
    required RecordChanges changes,
    required this._officeId,
    required this._id,
  }) {
    unawaited(reload());
    // The number of open properties.
    _subscription = changes
        .of({RecordKind.property})
        .listen((_) => unawaited(reload()));
  }

  final AgentRepository _agents;
  final InvitationRepository _invitations;
  final ConnectivityService _connectivity;

  /// The office of the signed-in user.
  final String _officeId;
  final String _id;
  late final StreamSubscription<void> _subscription;

  ViewState<Agent> _state = const ViewLoading();
  ViewState<Agent> get state => _state;

  /// Null when the agent did not join this office.
  String? _email;
  String? get email => _email;

  Future<void> reload() async {
    _set(const ViewLoading());
    try {
      _email = await _invitations.agentEmail(officeId: _officeId, agentId: _id);
      _set(ViewData(await _agents.read(_id)));
    } on AppException catch (error) {
      _set(ViewError(error));
    }
  }

  Future<void> remove(Agent agent) => runOnce(() async {
    await _connectivity.ensureOnline();
    try {
      await _agents.remove(agent);
    } on AppException {
      // The card may have changed in the meantime.
      await reload();
      rethrow;
    }
  });

  void _set(ViewState<Agent> state) {
    _state = state;
    notify();
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
