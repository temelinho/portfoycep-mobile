import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../models/app_notification.dart';
import '../models/invitation.dart';
import '../models/user_role.dart';
import '../repositories/invitation_repository.dart';
import '../repositories/notification_repository.dart';
import '../services/connectivity_service.dart';
import 'open_deals_checker.dart';
import 'session_state.dart';
import 'single_operation.dart';

/// Waiting invitations for the signed-in user (FR-OFF-04).
class ReceivedInvitationsProvider extends ChangeNotifier with SingleOperation {
  ReceivedInvitationsProvider({
    required this._connectivity,
    required this._invitations,
    required this._openDeals,
    required this._notifications,
  });

  static const _roles = {UserRole.customer, UserRole.propertyOwner};

  final ConnectivityService _connectivity;
  final InvitationRepository _invitations;
  final OpenDealsChecker _openDeals;
  final NotificationRepository _notifications;

  /// Who may see invitations now. Null for other roles, and while the address
  /// is not verified (K19).
  ({String uid, String email, String name, UserRole role})? _invited;

  ViewState<List<Invitation>> _state = const ViewLoading();
  ViewState<List<Invitation>> get state => _state;

  int get count => switch (_state) {
    ViewData(:final value) => value.length,
    _ => 0,
  };

  void follow(SessionState session) {
    final invited = switch (session) {
      SessionSignedIn(:final account, :final user)
          when account.emailVerified && _roles.contains(user.role) =>
        (uid: user.id, email: user.email, name: user.fullName, role: user.role),
      _ => null,
    };
    if (invited == _invited) return;
    _invited = invited;
    unawaited(reload());
  }

  Future<void> reload() async {
    _set(const ViewLoading());
    try {
      await refresh();
    } on AppException catch (error) {
      _set(ViewError(error));
    }
  }

  /// The invitations stay on the screen meanwhile, and also when this throws
  /// an [AppException].
  Future<void> refresh() async {
    final invited = _invited;
    if (invited == null) return _set(const ViewEmpty());
    final List<Invitation> found;
    try {
      found = await _invitations.received(invited.email);
    } on AppException {
      if (invited != _invited) return;
      rethrow;
    }
    // The user or their role may have changed while waiting.
    if (invited != _invited) return;
    _set(found.isEmpty ? const ViewEmpty() : ViewData(found));
  }

  Future<void> accept(Invitation invitation) => _answer(
    invitation,
    NotificationType.invitationAccepted,
    (uid, role) async {
      if (role == UserRole.customer) await _openDeals.ensureNone(uid);
      await _invitations.accept(invitation, uid: uid);
    },
  );

  Future<void> reject(Invitation invitation) => _answer(
    invitation,
    NotificationType.invitationRejected,
    (uid, _) => _invitations.reject(invitation.id, uid: uid),
  );

  Future<void> _answer(
    Invitation invitation,
    NotificationType type,
    Future<void> Function(String uid, UserRole role) action,
  ) => runOnce(() async {
    final invited = _invited;
    if (invited == null) return;
    await _connectivity.ensureOnline();
    try {
      await action(invited.uid, invited.role);
      unawaited(
        _notifications.send(
          NewNotification(
            type: type,
            sourceId: invitation.id,
            recipientId: invitation.officeId,
            actorId: invited.uid,
            subject: invited.name,
          ),
        ),
      );
    } finally {
      // Also after an error: the office may have cancelled the invitation.
      await reload();
    }
  });

  void _set(ViewState<List<Invitation>> state) {
    _state = state;
    notify();
  }
}
