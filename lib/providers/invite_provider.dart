import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/mail_result.dart';
import '../models/owner.dart';
import '../repositories/invitation_repository.dart';
import '../services/connectivity_service.dart';
import '../services/mail_service.dart';
import 'single_operation.dart';

/// Sends the invitation of one form. Trying again after an error cannot send
/// it twice, because the ids stay the same (AR-21).
class InviteProvider extends ChangeNotifier with SingleOperation {
  InviteProvider({
    required this._connectivity,
    required this._invitations,
    required this._mail,
  });

  final ConnectivityService _connectivity;
  final InvitationRepository _invitations;
  final MailService _mail;

  /// Whether the app also writes to the invited person (K36).
  bool get sendsEmail => _mail.isEnabled;

  /// Known after the invitation was sent.
  MailResult? get mailResult => _mailResult;
  MailResult? _mailResult;

  late final _id = _invitations.newId();
  late final _ownerId = _invitations.newOwnerId();

  Future<void> inviteAgent(AppUser sender, {required String email}) =>
      _send(() {
        return _invitations.inviteAgent(
          id: _id,
          officeId: sender.officeId!,
          email: email.toLowerCase(),
        );
      });

  Future<void> inviteOwner(
    AppUser sender, {
    required String email,
    required String fullName,
    required String phone,
  }) => _send(() {
    return _invitations.inviteNewOwner(
      id: _id,
      email: email.toLowerCase(),
      owner: Owner(
        id: _ownerId,
        officeId: sender.officeId!,
        createdBy: sender.id,
        fullName: fullName,
        phone: phone,
      ),
    );
  });

  /// The record of [owner] stays the same.
  Future<void> inviteSavedOwner(Owner owner, {required String email}) =>
      _send(() {
        return _invitations.inviteSavedOwner(
          id: _id,
          email: email.toLowerCase(),
          owner: owner,
        );
      });

  Future<void> _send(Future<void> Function() action) => runOnce(() async {
    await _connectivity.ensureOnline();
    await action();
    _mailResult = await _mail.sendInvitation(_id);
  });
}
