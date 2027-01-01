import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/app_user.dart';
import '../../models/mail_result.dart';
import '../../models/owner.dart';
import '../../models/user_role.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/invite_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/email_field.dart';
import '../../widgets/form_page.dart';
import '../../widgets/full_name_field.dart';
import '../../widgets/phone_field.dart';
import 'mail_result_message.dart';

const _howItArrives =
    'Davet, kişi bu e-postayla kaydolup adresini doğrulayınca uygulamada '
    'görünür.';
const _tellThem = '$_howItArrives Kendisine haber verin.';

/// Invites an agent or a property owner (FR-OFF-03).
class InviteSheet extends StatefulWidget {
  const InviteSheet._({required this.sender, this.owner});

  final AppUser sender;

  /// Only asks for the address of this record.
  final Owner? owner;

  /// Returns true when an invitation was sent.
  static Future<bool> show(BuildContext context, {Owner? owner}) async {
    final sender = context.read<SessionProvider>().user;
    if (sender == null) return false;
    final messenger = ScaffoldMessenger.of(context);
    final result = await showModalBottomSheet<MailResult>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider(
        create: (context) => InviteProvider(
          connectivity: context.read(),
          invitations: context.read(),
          mail: context.read(),
        ),
        child: InviteSheet._(sender: sender, owner: owner),
      ),
    );
    if (result == null) return false;
    messenger.showSnackBar(
      SnackBar(content: Text(result.message(fallback: _tellThem))),
    );
    return true;
  }

  @override
  State<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<InviteSheet> with FormSubmitter {
  final _email = TextEditingController();
  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  late UserRole _role = widget.owner == null
      ? UserRole.agent
      : UserRole.propertyOwner;

  @override
  void dispose() {
    _email.dispose();
    _fullName.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) =>
      Validators.email(value) ??
      (value!.trim().toLowerCase() == widget.sender.email
          ? 'Kendi adresinizi davet edemezsiniz.'
          : null);

  Future<void> _send() async {
    final invite = context.read<InviteProvider>();
    final navigator = Navigator.of(context);
    final email = _email.text.trim();
    final owner = widget.owner;
    final isSent = await submit(
      () => owner != null
          ? invite.inviteSavedOwner(owner, email: email)
          : _role == UserRole.agent
          ? invite.inviteAgent(widget.sender, email: email)
          : invite.inviteOwner(
              widget.sender,
              email: email,
              fullName: _fullName.text.trim(),
              phone: Formatters.digitsOf(_phone.text),
            ),
    );
    if (isSent && mounted) navigator.pop(invite.mailResult);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final invite = context.watch<InviteProvider>();
    final isBusy = invite.isBusy;
    final error = this.error;
    final owner = widget.owner;
    final asksForPerson = _role == UserRole.propertyOwner && owner == null;
    const gap = SizedBox(height: AppSpacing.lg);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Davet gönder', style: theme.textTheme.titleLarge),
            gap,
            if (owner != null)
              Text('${owner.fullName} · ${Formatters.phone(owner.phone)}')
            else
              SegmentedButton<UserRole>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: UserRole.agent, label: Text('Danışman')),
                  ButtonSegment(
                    value: UserRole.propertyOwner,
                    label: Text('Mal sahibi'),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: isBusy
                    ? null
                    : (roles) => setState(() => _role = roles.single),
              ),
            gap,
            EmailField(
              controller: _email,
              validator: _validateEmail,
              isOwnAddress: false,
              textInputAction: asksForPerson
                  ? TextInputAction.next
                  : TextInputAction.done,
            ),
            if (asksForPerson) ...[
              gap,
              FullNameField(controller: _fullName),
              gap,
              PhoneField(
                controller: _phone,
                textInputAction: TextInputAction.done,
              ),
            ],
            gap,
            Text(
              invite.sendsEmail
                  ? '$_howItArrives Kendisine e-posta gönderilir.'
                  : _tellThem,
              style: theme.textTheme.bodySmall,
            ),
            gap,
            if (error != null) ...[FormErrorMessage(error.message), gap],
            BusyButton(
              label: 'Davet gönder',
              isBusy: isBusy,
              onPressed: isOnline ? _send : null,
            ),
          ],
        ),
      ),
    );
  }
}
