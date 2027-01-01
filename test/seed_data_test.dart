import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/core/utils/turkish_order.dart';
import 'package:portfoycep/models/city.dart';
import 'package:portfoycep/models/permission.dart';
import 'package:portfoycep/models/property_feature.dart';
import 'package:portfoycep/models/user_role.dart';

Map<String, dynamic> _read(String name) =>
    jsonDecode(File('tool/seed/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// The permission table of the authorization document: role to permissions.
Map<String, Set<String>> _documentedPermissions() {
  const columns = [
    UserRole.officeOwner,
    UserRole.agent,
    UserRole.propertyOwner,
    UserRole.customer,
  ];
  final result = {for (final role in columns) role.id: <String>{}};
  final row = RegExp(r'^\| `([a-z]+\.[a-z]+)` \|(.*)\|$', multiLine: true);
  final document = File('docs/06-authentication-authorization.md')
      .readAsStringSync()
      .replaceAll('\r\n', '\n');
  for (final match in row.allMatches(document)) {
    final cells = match.group(2)!.split('|');
    for (final (index, role) in columns.indexed) {
      if (cells[index].contains('✓')) result[role.id]!.add(match.group(1)!);
    }
  }
  return result;
}

/// Names of the photos that the demo listings use, such as `villa_1`.
Set<String> _demoPhotos() {
  final script = File('tool/seed/demo_portfolio.js').readAsStringSync();
  return {
    for (final match in RegExp(r"'([a-z]+_\d)'").allMatches(script))
      match.group(1)!,
  };
}

void main() {
  test('TS-94: demo fotoğrafları ilan fotoğrafının sınırlarına uyar', () {
    final names = _demoPhotos();
    expect(names, isNotEmpty);
    expect(
      {
        for (final file in Directory('tool/seed/demo_photos').listSync())
          file.uri.pathSegments.last,
      },
      {
        for (final name in names) ...['$name.jpg', '${name}_thumb.jpg'],
      },
    );
    for (final name in names) {
      for (final (file, limit) in [(name, 200), ('${name}_thumb', 20)]) {
        final bytes = File('tool/seed/demo_photos/$file.jpg').readAsBytesSync();
        expect(bytes.take(2), [0xFF, 0xD8], reason: file);
        expect(bytes.length, lessThanOrEqualTo(limit * 1024), reason: file);
      }
    }
  });

  group('TS-38: başlangıç verisi', () {
    test('roller yetkilendirme dokümanıyla aynıdır', () {
      final roles = _read('roles');
      expect(roles.keys.toSet(), {for (final role in UserRole.values) role.id});

      final permissions = {
        for (final MapEntry(:key, :value) in roles.entries)
          key: ((value as Map)['permissions'] as List).cast<String>().toSet(),
      };
      expect(permissions, _documentedPermissions());
      expect(permissions.values.expand((ids) => ids).toSet(), {
        for (final permission in Permission.values) permission.id,
      });
      for (final role in UserRole.values) {
        expect((roles[role.id] as Map)['name'], role.label);
      }
    });

    test('ilan özellikleri okunur, adları ve sıraları tekrar etmez', () {
      final features = [
        for (final MapEntry(:key, :value) in _read('property_features').entries)
          PropertyFeature.fromMap(key, value as Map<String, dynamic>),
      ];
      expect(features, hasLength(20));
      expect({for (final feature in features) feature.name}, hasLength(20));
      expect({for (final feature in features) feature.order}, hasLength(20));
    });

    test('81 il ve 973 ilçe vardır, kimlikler tekrar etmez', () {
      final cities = [
        for (final MapEntry(:key, :value) in _read('locations').entries)
          City.fromMap(key, value as Map<String, dynamic>),
      ];
      expect(cities.map((city) => city.id), [
        for (var plate = 1; plate <= 81; plate++) '$plate'.padLeft(2, '0'),
      ]);
      expect(cities.map((city) => city.name).toSet(), hasLength(81));

      final districts = [for (final city in cities) ...city.districts];
      expect(districts, hasLength(973));
      expect(districts.map((district) => district.id).toSet(), hasLength(973));
      for (final city in cities) {
        final names = [for (final district in city.districts) district.name];
        expect(names, isNotEmpty);
        expect(names, [...names]..sort(compareTurkish), reason: city.name);
        for (final district in city.districts) {
          expect(district.id, matches('^${city.id}-[a-z0-9-]+\$'));
        }
      }
    });
  });
}
