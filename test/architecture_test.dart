import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Layers that each folder may use, from docs/03-technical-architecture.md,
/// section 3. A folder may always use itself.
const _allowedLayers = {
  'screens': {'providers', 'widgets', 'models', 'core'},
  'widgets': {'models', 'core'},
  'providers': {'repositories', 'services', 'models', 'core'},
  'repositories': {'models', 'core'},
  'services': {'models', 'core'},
  'models': {'core'},
  'core': <String>{},
};

/// AR-01: the only places that may import each Firebase package.
const _packageOwners = {
  'cloud_firestore': {'repositories', 'models', 'main.dart'},
  'firebase_auth': {'services', 'main.dart'},
};

final _import = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

/// Returns the rule violations of one file. [path] is relative to `lib/`.
List<String> violations(String path, String source) {
  final layer = path.split('/').first;
  final found = <String>[];

  for (final line in source.split('\n')) {
    final uri = _import.firstMatch(line)?.group(1);
    if (uri == null || uri.startsWith('dart:')) continue;

    String target;
    if (uri.startsWith('package:')) {
      final package = uri.substring('package:'.length).split('/').first;
      final owners = _packageOwners[package];
      if (owners != null && !owners.contains(layer)) {
        found.add('$path: $package');
      }
      if (package != 'portfoycep') continue;
      target = uri.substring('package:portfoycep/'.length);
    } else {
      target = Uri.parse(path).resolve(uri).path;
    }

    final allowed = _allowedLayers[layer];
    // main.dart and app.dart put the layers together.
    if (allowed == null || path.startsWith('core/router/')) continue;
    final targetLayer = target.split('/').first;
    if (targetLayer != layer && !allowed.contains(targetLayer)) {
      found.add('$path: $target');
    }
  }
  return found;
}

void main() {
  test('AR-01: katmanlar yalnızca izin verilenleri kullanır', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);

    final found = [
      for (final file in files)
        ...violations(
          file.path.replaceAll(r'\', '/').substring('lib/'.length),
          file.readAsStringSync(),
        ),
    ];
    expect(found, isEmpty);
  });

  test('denetim kurala aykırı importları yakalar', () {
    const firestore = "import 'package:cloud_firestore/cloud_firestore.dart';";
    expect(violations('screens/a/a.dart', firestore), hasLength(1));
    expect(violations('providers/a.dart', firestore), hasLength(1));
    expect(violations('repositories/a.dart', firestore), isEmpty);

    const auth = "import 'package:firebase_auth/firebase_auth.dart';";
    expect(violations('repositories/a.dart', auth), hasLength(1));
    expect(violations('services/a.dart', auth), isEmpty);

    const relative = "import '../../repositories/a.dart';";
    expect(violations('screens/a/a.dart', relative), hasLength(1));
    const absolute = "import 'package:portfoycep/providers/a.dart';";
    expect(violations('widgets/a.dart', absolute), hasLength(1));
    expect(violations('screens/a/a.dart', absolute), isEmpty);
  });
}
