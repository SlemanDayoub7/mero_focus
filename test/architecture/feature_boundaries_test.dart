import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Guards the refactored structure: the shared focus core must stay at the
// bottom of the graph, features may only depend on what they declare, and
// domain code must stay pure Dart. These rules are structural, so they are
// cheap to check and catch a wrong import before a reviewer does.

final _importPattern = RegExp(
  r"^\s*(?:import|export)\s+'([^']+)'",
  multiLine: true,
);

/// Everything a feature may reach for in another feature.
const _allowedEdges = <String, Set<String>>{
  'background_overlay': {'focus', 'timer'},
  'capture': <String>{},
  'focus': <String>{},
  'home': {
    'background_overlay',
    'focus',
    'planner',
    'reports',
    'settings',
    'timer',
  },
  // The home-screen widgets aggregate focus streaks, daily progress and the
  // next scheduled reminder, so they read from both focus and planner.
  'integrations': {'focus', 'home', 'planner', 'timer'},
  'planner': {'focus'},
  'reports': {'focus'},
  'review': <String>{},
  'settings': {'background_overlay', 'focus'},
  'timer': {'focus'},
};

/// The composition root: the router must know every screen to build it, so it
/// is the one place in `core` allowed to import features.
const _routerPrefix = 'lib/core/routing/';

List<File> _dartFiles() {
  final lib = Directory('lib');
  expect(lib.existsSync(), isTrue, reason: 'run the tests from the repo root');
  return lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .where((file) => !file.path.endsWith('.g.dart'))
      .toList();
}

String _relative(File file) =>
    file.path.replaceAll('\\', '/').replaceFirst(RegExp(r'^\./'), '');

/// Absolute lib-relative path of an import spec, or null for packages.
String? _resolve(String from, String spec) {
  if (spec.startsWith('dart:') || spec.startsWith('package:')) return null;
  final segments = <String>[];
  for (final segment in '$from/$spec'.split('/')) {
    if (segment.isEmpty || segment == '.') continue;
    if (segment == '..') {
      if (segments.isNotEmpty) segments.removeLast();
    } else {
      segments.add(segment);
    }
  }
  return segments.join('/');
}

String? _featureOf(String path) {
  final parts = path.split('/');
  if (parts.length > 2 && parts[0] == 'lib' && parts[1] == 'features') {
    return parts[2];
  }
  return null;
}

String? _layerOf(List<String> parts) =>
    parts.length > 3 && parts[0] == 'lib' && parts[1] == 'features'
    ? parts[3]
    : null;

Iterable<({String source, String spec, String? target})> _edges(
  bool Function(List<String> sourceParts) where,
) sync* {
  for (final file in _dartFiles()) {
    final source = _relative(file);
    final sourceParts = source.split('/');
    if (!where(sourceParts)) continue;
    for (final match in _importPattern.allMatches(file.readAsStringSync())) {
      final spec = match.group(1)!;
      final target = spec.startsWith('package:')
          ? null
          : _resolve(source.substring(0, source.lastIndexOf('/')), spec);
      yield (source: source, spec: spec, target: target);
    }
  }
}

void expectNoViolations(List<String> violations, String rule) {
  expect(
    violations,
    isEmpty,
    reason: 'Broken rule: $rule\n${violations.join('\n')}',
  );
}

void main() {
  test('core never depends on a feature', () {
    final violations = <String>[];
    for (final file in _dartFiles()) {
      final source = _relative(file);
      if (!source.startsWith('lib/core/') || source.startsWith(_routerPrefix)) {
        continue;
      }
      for (final spec
          in _importPattern
              .allMatches(file.readAsStringSync())
              .map((m) => m.group(1)!)) {
        final target = spec.startsWith('package:mero_focus/')
            ? 'lib/${spec.substring('package:mero_focus/'.length)}'
            : _resolve(source.substring(0, source.lastIndexOf('/')), spec);
        if (target?.startsWith('lib/features/') ?? false) {
          violations.add('$source -> $spec');
        }
      }
    }
    expectNoViolations(violations, 'core must not import features');
  });

  test('features only depend on the features below them', () {
    final violations = <String>[];
    for (final edge in _edges((_) => true)) {
      final sourceFeature = _featureOf(edge.source);
      final targetFeature = _featureOf(edge.target ?? '');
      if (sourceFeature == null ||
          targetFeature == null ||
          sourceFeature == targetFeature) {
        continue;
      }
      final allowed =
          _allowedEdges[sourceFeature] ?? const <String>{}; // unknown feature
      if (!allowed.contains(targetFeature)) {
        violations.add(
          '${edge.source} -> ${edge.target} '
          '($sourceFeature may not import $targetFeature)',
        );
      }
    }
    expectNoViolations(violations, 'feature dependency graph');
    expect(
      _featuresInUse().difference(_allowedEdges.keys.toSet()),
      isEmpty,
      reason: 'add every feature to _allowedEdges',
    );
  });

  test('domain stays pure Dart', () {
    final violations = <String>[];
    for (final edge in _edges((parts) => _layerOf(parts) == 'domain')) {
      final spec = edge.spec;
      final packageViolation =
          spec.startsWith('dart:ui') ||
          spec.startsWith('package:flutter') ||
          spec.startsWith('package:drift');
      final layerViolation =
          (edge.target?.contains('/presentation/') ?? false) ||
          (edge.target?.contains('/data/') ?? false);
      if (packageViolation || layerViolation) {
        violations.add('${edge.source} -> $spec');
      }
    }
    expectNoViolations(
      violations,
      'domain must not use Flutter, Drift or layers',
    );
  });

  test('presentation never reaches into another feature data layer', () {
    final violations = <String>[];
    for (final edge in _edges((parts) => _layerOf(parts) == 'presentation')) {
      final sourceFeature = _featureOf(edge.source);
      final target = edge.target;
      if (sourceFeature == null || target == null) continue;
      final targetFeature = _featureOf(target);
      if (targetFeature != null &&
          targetFeature != sourceFeature &&
          target.contains('/data/')) {
        violations.add('${edge.source} -> $target');
      }
    }
    expectNoViolations(violations, 'cross-feature data access');
  });
}

Set<String> _featuresInUse() {
  final features = <String>{};
  for (final file in _dartFiles()) {
    final feature = _featureOf(_relative(file));
    if (feature != null) features.add(feature);
  }
  return features;
}
