import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:portfoycep/core/errors/app_exception.dart';
import 'package:portfoycep/core/state/view_state.dart';
import 'package:portfoycep/models/account_type.dart';
import 'package:portfoycep/models/permission.dart';
import 'package:portfoycep/models/user_role.dart';
import 'package:portfoycep/providers/permission_provider.dart';
import 'package:portfoycep/providers/session_state.dart';

import '../support/session_harness.dart';

void main() {
  late MockRoleRepository roles;
  late PermissionProvider permissions;

  setUpAll(() => registerFallbackValue(UserRole.customer));
  setUp(() {
    roles = MockRoleRepository();
    permissions = PermissionProvider(roles);
  });

  SessionState signedInAs(UserRole role) =>
      SessionSignedIn(ayse, userOf(ayse, role: role));

  test('izinler rolle birlikte değişir', () async {
    when(() => roles.permissionsOf(UserRole.customer))
        .thenAnswer((_) async => {Permission.officeCreate});
    when(() => roles.permissionsOf(UserRole.officeOwner))
        .thenAnswer((_) async => {Permission.officeUpdate});

    permissions.follow(signedInAs(UserRole.customer));
    expect(permissions.can(Permission.officeCreate), isFalse);
    await pumpEventQueue();
    expect(permissions.can(Permission.officeCreate), isTrue);

    permissions
      ..follow(signedInAs(UserRole.customer))
      ..follow(signedInAs(UserRole.officeOwner));
    await pumpEventQueue();
    expect(permissions.can(Permission.officeCreate), isFalse);
    expect(permissions.can(Permission.officeUpdate), isTrue);
    verify(() => roles.permissionsOf(UserRole.customer)).called(1);

    permissions.follow(const SessionSignedOut());
    expect(permissions.can(Permission.officeUpdate), isFalse);
  });

  test('TS-92: müşteri izinleri müşteri hesabı ister (BR-20)', () async {
    when(() => roles.permissionsOf(UserRole.customer)).thenAnswer(
      (_) async => {
        ...Permission.ofCustomers,
        Permission.officeCreate,
        Permission.appointmentCancel,
      },
    );
    for (final type in AccountType.values) {
      permissions
        ..follow(const SessionSignedOut())
        ..follow(SessionSignedIn(ayse, userOf(ayse, accountType: type)));
      await pumpEventQueue();
      for (final permission in Permission.ofCustomers) {
        expect(
          permissions.can(permission),
          type == AccountType.customer,
          reason: '${type.id}, ${permission.id}',
        );
      }
      expect(permissions.can(Permission.officeCreate), isTrue);
      expect(permissions.can(Permission.appointmentCancel), isTrue);
    }
  });

  test('eski rolün geç gelen cevabı kullanılmaz', () async {
    final late = Completer<Set<Permission>>();
    when(() => roles.permissionsOf(UserRole.officeOwner))
        .thenAnswer((_) => late.future);
    when(() => roles.permissionsOf(UserRole.customer))
        .thenAnswer((_) async => {});

    permissions
      ..follow(signedInAs(UserRole.officeOwner))
      ..follow(signedInAs(UserRole.customer));
    await pumpEventQueue();
    late.complete({Permission.officeUpdate});
    await pumpEventQueue();
    expect(permissions.can(Permission.officeUpdate), isFalse);
  });

  test('okunamazsa izin yoktur, yeniden denenebilir', () async {
    when(() => roles.permissionsOf(any()))
        .thenThrow(AppException(AppErrorKind.network));
    permissions.follow(signedInAs(UserRole.customer));
    await pumpEventQueue();
    expect(permissions.state, isA<ViewError<Set<Permission>>>());
    expect(permissions.can(Permission.officeCreate), isFalse);

    when(() => roles.permissionsOf(any()))
        .thenAnswer((_) async => {Permission.officeCreate});
    await permissions.retry();
    expect(permissions.can(Permission.officeCreate), isTrue);
  });
}
