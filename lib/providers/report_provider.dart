import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/agent.dart';
import '../models/app_user.dart';
import '../models/portfolio_scope.dart';
import '../models/property.dart';
import '../models/report.dart';
import '../models/user_role.dart';
import '../repositories/agent_repository.dart';
import '../repositories/property_repository.dart';
import '../repositories/report_repository.dart';

/// Numbers of an office, or of one agent (SCR-29).
class ReportProvider extends ChangeNotifier {
  ReportProvider({
    required this._reports,
    required this._properties,
    required this._agents,
    required this._user,
  }) {
    unawaited(reload());
  }

  final ReportRepository _reports;
  final PropertyRepository _properties;
  final AgentRepository _agents;
  final AppUser _user;
  bool _isDisposed = false;

  /// Answers for an earlier period are left out.
  int _round = 0;

  ReportPeriod _period = ReportPeriod.month;
  ReportPeriod get period => _period;

  ViewState<Report> _state = const ViewLoading();
  ViewState<Report> get state => _state;

  bool get isOffice => _user.role == UserRole.officeOwner;

  void choose(ReportPeriod period) {
    if (period == _period) return;
    _period = period;
    unawaited(reload());
  }

  Future<void> reload() async {
    final round = ++_round;
    _state = const ViewLoading();
    _notify();
    ViewState<Report> result;
    try {
      result = ViewData(await _read());
    } on AppException catch (error) {
      result = ViewError(error);
    }
    if (round != _round) return;
    _state = result;
    _notify();
  }

  Future<Report> _read() async {
    final scope = PortfolioScope.of(_user);
    final from = _period.startAt(DateTime.now());
    final counts = Future.wait([
      for (final status in PropertyStatus.values)
        _properties.count(scope, status),
    ]);
    final numbers = _reports.numbers(scope, from);
    final agents = isOffice ? _compare(from) : null;
    final logs = isOffice ? _reports.lastLogs(scope.officeId) : null;
    await Future.wait([counts, numbers, ?agents, ?logs]);
    return Report(
      properties: Map.fromIterables(PropertyStatus.values, await counts),
      numbers: await numbers,
      agents: await agents ?? const [],
      logs: await logs ?? const [],
    );
  }

  Future<List<(Agent, PeriodNumbers)>> _compare(DateTime from) async {
    final officeId = _user.officeId ?? '';
    final agents = <Agent>[];
    Object? next;
    do {
      final page = await _agents.active(officeId, after: next);
      agents.addAll(page.items);
      next = page.next;
    } while (next != null);
    return Future.wait([
      for (final agent in agents)
        _reports
            .numbers(
              PortfolioScope(officeId: officeId, agentId: agent.id),
              from,
            )
            .then((numbers) => (agent, numbers)),
    ]);
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
