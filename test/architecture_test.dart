// Enforces the dependency rules in ARCHITECTURE.md by scanning imports.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _import = RegExp(r'''^import\s+['"]([^'"]+)['"]''', multiLine: true);

class _Source {
  _Source(this.path, this.imports);

  /// Path relative to `lib/`, with forward slashes.
  final String path;

  /// Imports resolved to `lib/`-relative paths, or kept as `package:` URIs.
  final List<String> imports;

  String? get feature => _featureOf(path);
  String? get layer => _layerOf(path);
}

String? _featureOf(String path) {
  final m = RegExp(r'^features/([^/]+)/').firstMatch(path);
  return m?.group(1);
}

String? _layerOf(String path) {
  final m = RegExp(r'^features/[^/]+/(domain|data|presentation)/')
      .firstMatch(path);
  return m?.group(1);
}

List<_Source> _loadSources() {
  final lib = Directory('lib');
  return lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map((file) {
    final path = file.path.replaceAll(r'\', '/').substring('lib/'.length);
    final self = Uri.parse('file:///lib/$path');
    final imports = _import.allMatches(file.readAsStringSync()).map((m) {
      final target = m.group(1)!;
      if (target.startsWith('package:weather_app/')) {
        return target.substring('package:weather_app/'.length);
      }
      if (target.contains(':')) return target;
      return self.resolve(target).path.substring('/lib/'.length);
    }).toList();
    return _Source(path, imports);
  }).toList();
}

void main() {
  final sources = _loadSources();

  test('found the source tree', () {
    expect(sources.where((s) => s.layer == 'domain'), isNotEmpty);
  });

  test('domain is pure Dart: no Flutter, Riverpod, http or storage', () {
    const banned = [
      'package:flutter',
      'package:material_ui',
      'package:flutter_riverpod',
      'package:riverpod',
      'package:http',
      'package:shared_preferences',
      'package:geolocator',
      'package:geocoding',
    ];
    final violations = [
      for (final s in sources.where((s) => s.layer == 'domain'))
        for (final i in s.imports)
          if (banned.any(i.startsWith)) '${s.path} -> $i',
    ];
    expect(violations, isEmpty);
  });

  test('domain depends only on domain code and core/error', () {
    final violations = [
      for (final s in sources.where((s) => s.layer == 'domain'))
        for (final i in s.imports)
          if (!i.contains(':') &&
              _layerOf(i) != 'domain' &&
              !i.startsWith('core/error/'))
            '${s.path} -> $i',
    ];
    expect(violations, isEmpty);
  });

  test('data never imports presentation', () {
    final violations = [
      for (final s in sources.where((s) => s.layer == 'data'))
        for (final i in s.imports)
          if (_layerOf(i) == 'presentation' || i.startsWith('core/presentation/'))
            '${s.path} -> $i',
    ];
    expect(violations, isEmpty);
  });

  test('features never import another feature\'s data layer', () {
    final violations = [
      for (final s in sources.where((s) => s.feature != null))
        for (final i in s.imports)
          if (_featureOf(i) != null &&
              _featureOf(i) != s.feature &&
              _layerOf(i) == 'data')
            '${s.path} -> $i',
    ];
    expect(violations, isEmpty);
  });

  test('only presentation/providers files import the data layer', () {
    final violations = [
      for (final s in sources.where((s) => s.layer == 'presentation'))
        if (!s.path.contains('/presentation/providers/'))
          for (final i in s.imports)
            if (_layerOf(i) == 'data') '${s.path} -> $i',
    ];
    expect(violations, isEmpty);
  });

  test('core never imports features', () {
    final violations = [
      for (final s in sources.where((s) => s.path.startsWith('core/')))
        for (final i in s.imports)
          if (i.startsWith('features/')) '${s.path} -> $i',
    ];
    expect(violations, isEmpty);
  });
}
