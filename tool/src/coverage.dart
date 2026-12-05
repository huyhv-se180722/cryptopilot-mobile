// Reads `coverage/lcov.info` from `flutter test --coverage` and groups line
// coverage by area (core module, or feature and layer) for the evidence report
// and the coverage gates of D-165.

class FileCoverage {
  FileCoverage(this.path, this.found, this.hit);

  /// Package-relative, forward slashes (`lib/features/home/data/home_api.dart`).
  final String path;
  final int found;
  final int hit;

  double get percent => found == 0 ? 100 : 100 * hit / found;

  /// `features/home/data`, `core/http`, or `app` for top-level files.
  String get area {
    final parts = path.split('/');
    if (parts.length > 3 && parts[1] == 'features') {
      return parts.sublist(1, parts.length > 4 ? 4 : 3).join('/');
    }
    if (parts.length > 3) return parts.sublist(1, 3).join('/');
    return parts.length == 3 ? parts[1] : 'app';
  }

  /// `data`, `domain`, `application`, `presentation` for feature files.
  String? get layer {
    final parts = path.split('/');
    return parts.length > 4 && parts[1] == 'features' ? parts[3] : null;
  }

  /// Files written by tools from the ARB or other sources, not by hand.
  bool get generated =>
      path.contains('/app_localizations') ||
      path.endsWith('.g.dart') ||
      path.endsWith('.freezed.dart');
}

class Totals {
  Totals(this.found, this.hit);

  final int found;
  final int hit;

  double get percent => found == 0 ? 100 : 100 * hit / found;

  static Totals of(Iterable<FileCoverage> files) => Totals(
    files.fold(0, (sum, f) => sum + f.found),
    files.fold(0, (sum, f) => sum + f.hit),
  );
}

List<FileCoverage> parseLcov(String lcov) {
  final files = <FileCoverage>[];
  String? path;
  var found = 0;
  var hit = 0;
  for (final raw in lcov.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('SF:')) {
      path = _relative(line.substring(3));
      found = 0;
      hit = 0;
    } else if (line.startsWith('LF:')) {
      found = int.tryParse(line.substring(3)) ?? 0;
    } else if (line.startsWith('LH:')) {
      hit = int.tryParse(line.substring(3)) ?? 0;
    } else if (line == 'end_of_record' && path != null) {
      files.add(FileCoverage(path, found, hit));
      path = null;
    }
  }
  files.sort((a, b) => a.path.compareTo(b.path));
  return files;
}

/// Hand-written files only: the gates and the report leave generated code out.
List<FileCoverage> handWritten(List<FileCoverage> files) =>
    files.where((f) => !f.generated).toList();

Map<String, Totals> byArea(List<FileCoverage> files) {
  final areas = <String, List<FileCoverage>>{};
  for (final f in files) {
    areas.putIfAbsent(f.area, () => []).add(f);
  }
  return {
    for (final key in areas.keys.toList()..sort()) key: Totals.of(areas[key]!),
  };
}

Map<String, Totals> byLayer(List<FileCoverage> files) {
  final layers = <String, List<FileCoverage>>{};
  for (final f in files) {
    layers.putIfAbsent(f.layer ?? 'core and app', () => []).add(f);
  }
  return {
    for (final key in layers.keys.toList()..sort())
      key: Totals.of(layers[key]!),
  };
}

String _relative(String path) {
  final normal = path.replaceAll(r'\', '/');
  final at = normal.lastIndexOf('/lib/');
  if (at >= 0) return normal.substring(at + 1);
  return normal;
}
