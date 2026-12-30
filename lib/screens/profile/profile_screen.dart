import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/form_page.dart';
import '../../widgets/full_name_field.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/read_only_field.dart';
import '../../widgets/user_avatar.dart';
import '../shared/email_verification_section.dart';
import 'photo_options_sheet.dart';

/// SCR-30.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return switch (context.watch<SessionProvider>().state) {
      final SessionSignedIn session => _ProfileForm(session: session),
      // For a moment while the session ends, before the router reacts.
      _ => const Scaffold(),
    };
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({required this.session});

  final SessionSignedIn session;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> with FormSubmitter {
  late final _fullName = TextEditingController(text: _user.fullName);
  late final _phone = TextEditingController(
    text: Formatters.phone(_user.phone),
  );

  /// The unsaved photo. Null means that the saved one stays.
  Uint8List? Function()? _newPhoto;

  AppUser get _user => widget.session.user;

  /// The user with the values on the screen.
  AppUser get _draft => _user.copyWith(
    fullName: _fullName.text.trim(),
    phone: Formatters.digitsOf(_phone.text),
    avatar: _newPhoto,
  );

  @override
  void initState() {
    super.initState();
    _fullName.addListener(_onEdited);
    _phone.addListener(_onEdited);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_pickPhoto((profile) => profile.recoverLostPhoto())),
    );
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// Opens or closes the save button.
  void _onEdited() => setState(() {});

  Future<void> _changePhoto() async {
    final option = await PhotoOptionsSheet.show(context, [
      if (context.read<ProfileProvider>().hasCamera) PhotoOption.camera,
      PhotoOption.gallery,
      if (_draft.avatar != null) PhotoOption.remove,
    ]);
    if (option == null || !mounted) return;
    if (option == PhotoOption.remove) {
      setState(() => _newPhoto = () => null);
      return;
    }
    await _pickPhoto(
      (profile) => profile.pickPhoto(fromCamera: option == PhotoOption.camera),
    );
  }

  Future<void> _pickPhoto(
    Future<Uint8List?> Function(ProfileProvider profile) pick,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final photo = await pick(context.read<ProfileProvider>());
      if (photo == null || !mounted) return;
      setState(() => _newPhoto = () => photo);
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _save() async {
    final profile = context.read<ProfileProvider>();
    final messenger = ScaffoldMessenger.of(context);
    if (await submit(() => profile.save(_draft))) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Profiliniz güncellendi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.session.account;
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final profile = context.watch<ProfileProvider>();
    const gap = SizedBox(height: AppSpacing.lg);

    return FormPage(
      title: 'Profil',
      formKey: formKey,
      error: error,
      banner: isOnline ? null : const OfflineBanner(),
      actions: [
        IconButton(
          tooltip: 'Ayarlar',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.push(AppRoutes.settings),
        ),
      ],
      action: BusyButton(
        label: 'Kaydet',
        isBusy: profile.isBusy,
        onPressed: isOnline && _draft != _user ? _save : null,
      ),
      children: [
        if (!account.emailVerified) ...[
          EmailVerificationSection(account: account),
          gap,
        ],
        Center(
          child: UserAvatar(
            fullName: _user.fullName,
            image: _draft.avatar,
            radius: 48,
          ),
        ),
        Center(
          child: TextButton(
            onPressed: profile.isBusy || profile.isPicking
                ? null
                : _changePhoto,
            child: const Text('Fotoğrafı değiştir'),
          ),
        ),
        gap,
        FullNameField(controller: _fullName),
        gap,
        PhoneField(controller: _phone, textInputAction: TextInputAction.done),
        gap,
        ReadOnlyField(label: 'E-posta', value: account.email),
        gap,
        ReadOnlyField(label: 'Rol', value: _user.role.label),
        ...switch (_user.role) {
          UserRole.customer || UserRole.propertyOwner => [
            gap,
            _PageLink(
              icon: Icons.mail_outline,
              label: 'Gelen davetler',
              onTap: () => context.push(AppRoutes.myInvitations),
            ),
          ],
          UserRole.officeOwner => [
            gap,
            _PageLink(
              icon: Icons.storefront_outlined,
              label: 'Ofis bilgileri',
              onTap: () => context.push(AppRoutes.office),
            ),
          ],
          UserRole.agent => const <Widget>[],
        },
      ],
    );
  }
}

class _PageLink extends StatelessWidget {
  const _PageLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
