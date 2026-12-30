import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/agent.dart';
import '../repositories/agent_repository.dart';
import '../services/connectivity_service.dart';
import 'single_operation.dart';

/// One agent, and their removal from the office (SCR-25).
class AgentDetailProvider extends ChangeNotifier with SingleOperation {
  AgentDetailProvider({
    required this._agents,
    required this._connectivity,
    required this._id,
  }) {
    unawaited(reload());
  }

  final AgentRepository _agents;
  final ConnectivityService _connectivity;
  final String _id;

  ViewState<Agent> _state = const ViewLoading();
  ViewState<Agent> get state => _state;

  Future<void> reload() async {
    _set(const ViewLoading());
    try {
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
}
