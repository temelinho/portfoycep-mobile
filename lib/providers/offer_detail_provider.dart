import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/agent.dart';
import '../models/app_user.dart';
import '../models/appointment.dart' show CustomerContact;
import '../models/offer.dart';
import '../models/property.dart';
import '../models/user_role.dart';
import '../repositories/agent_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/offer_repository.dart';
import '../repositories/property_repository.dart';
import '../services/connectivity_service.dart';
import 'offer_messages.dart';
import 'property_deals.dart';
import 'record_changes.dart';
import 'single_operation.dart';

@immutable
class OfferPage {
  const OfferPage({
    required this.offer,
    required this.history,
    required this.agent,
    this.property,
    this.contact,
  });

  final Offer offer;
  final List<OfferEvent> history;
  final Agent agent;

  /// Null when the user may not open it any more.
  final Property? property;

  /// Only for the office.
  final CustomerContact? contact;

  /// The customer said yes to a counter offer. This is not the acceptance.
  bool get isCounterApproved =>
      offer.status == OfferStatus.pending &&
      history.lastOrNull?.action == OfferAction.approveCounter;
}

/// One offer and the steps of the bargain (SCR-15).
class OfferDetailProvider extends ChangeNotifier with SingleOperation {
  OfferDetailProvider({
    required this._offers,
    required this._properties,
    required this._agents,
    required this._notifications,
    required this._deals,
    required this._connectivity,
    required this._changes,
    required this._user,
    required this._id,
  }) {
    unawaited(reload());
  }

  final OfferRepository _offers;
  final PropertyRepository _properties;
  final AgentRepository _agents;
  final NotificationRepository _notifications;
  final PropertyDeals _deals;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;
  final AppUser _user;
  final String _id;

  ViewState<OfferPage> _state = const ViewLoading();
  ViewState<OfferPage> get state => _state;

  bool isCustomerOf(Offer offer) => offer.customerId == _user.id;

  bool isAgentOf(Offer offer) =>
      _user.role == UserRole.agent && offer.agentId == _user.id;

  /// BR-11
  bool isTurnOf(Offer offer) =>
      (offer.waitsForAgent && isAgentOf(offer)) ||
      (offer.waitsForCustomer && isCustomerOf(offer));

  Future<void> reload() async {
    _state = const ViewLoading();
    notify();
    await _load();
  }

  Future<void> _load() async {
    try {
      final offer = await _offers.read(_id);
      final history = _offers.history(_id);
      final agent = _agents.read(offer.agentId);
      final property = _properties.readIfVisible(offer.propertyId);
      final contact = offer.officeId == _user.officeId
          ? _offers.readContact(_id)
          : null;
      await Future.wait([history, agent, property, ?contact]);
      _state = ViewData(
        OfferPage(
          offer: offer,
          history: await history,
          agent: await agent,
          property: await property,
          contact: await contact,
        ),
      );
    } on AppException catch (error) {
      _state = ViewError(error);
    }
    notify();
  }

  Future<void> move(
    Offer offer,
    OfferAction action, {
    int? amount,
    String? note,
  }) => _run(() async {
    final saved = await _offers.move(
      offer,
      action,
      actor: _user,
      amount: amount,
      note: note,
    );
    _changes.report(RecordKind.offer);
    unawaited(
      sendOfferNotifications(
        _notifications,
        saved,
        actorId: _user.id,
        isCounterApproved: action == OfferAction.approveCounter,
      ),
    );
  });

  /// What closing the property ends besides this offer.
  Future<OpenDealCounts> othersOf(Property property) async {
    final counts = await _deals.countOpen(property, _user);
    return (offers: counts.offers - 1, appointments: counts.appointments);
  }

  /// BR-12
  Future<void> accept(Offer offer, Property property) => _run(() async {
    final saved = await _offers.accept(offer, property, actor: _user);
    unawaited(sendOfferNotifications(_notifications, saved, actorId: _user.id));
    await _deals.settle(
      await _properties.readIfVisible(property.id) ?? property,
      _user,
    );
    _changes
      ..report(RecordKind.property)
      ..report(RecordKind.offer);
  });

  Future<void> _run(Future<void> Function() action) => runOnce(() async {
    await _connectivity.ensureOnline();
    try {
      await action();
    } finally {
      // Also after an error: the other side may have changed it.
      await _load();
    }
  });
}
