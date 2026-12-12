// Joachim design kit — code generator.
//
// Reads the language-agnostic sources in `design/` and writes every
// platform package from them:
//
//   design/tokens.json  ->  packages/joachim_ui/lib/src/foundation/tokens.g.dart
//                       ->  packages/joachim_tokens_css/joachim-tokens.css
//   design/mascot/*.svg ->  packages/joachim_ui/assets/mascot/
//   design/fonts/*      ->  packages/joachim_ui/fonts/
//
// Usage (from the repository root):
//   dart run tool/generate.dart          # write the files
//   dart run tool/generate.dart --check  # fail if anything is out of date (CI)
//
// No dependency beyond the Dart SDK, so it runs without `pub get`.
// To add a new target language later, add a `_writeXxx` function below.

import 'dart:convert';
import 'dart:io';

final _root = Directory.fromUri(Platform.script.resolve('..'));
String _p(String rel) => '${_root.path}$rel';

late final bool _check;
final _stale = <String>[];

void main(List<String> args) {
  _check = args.contains('--check');
  final tokens =
      jsonDecode(File(_p('design/tokens.json')).readAsStringSync()) as Map<String, dynamic>;

  _emit('packages/joachim_ui/lib/src/foundation/tokens.g.dart', _dart(tokens));
  _emit('packages/joachim_tokens_css/joachim-tokens.css', _css(tokens));
  _mirror('design/mascot', 'packages/joachim_ui/assets/mascot', (n) => n.endsWith('.svg'));
  _mirror('design/fonts', 'packages/joachim_ui/fonts', (n) => n.endsWith('.ttf') || n.endsWith('.txt'));

  if (_check && _stale.isNotEmpty) {
    stderr.writeln('Out of date (run `dart run tool/generate.dart`):');
    for (final s in _stale) {
      stderr.writeln('  - $s');
    }
    exit(1);
  }
  stdout.writeln(_check ? 'All generated files are up to date.' : 'Generated.');
}

// ---------------------------------------------------------------- file I/O

void _emit(String rel, String content) => _emitBytes(rel, utf8.encode(content));

void _emitBytes(String rel, List<int> bytes) {
  final f = File(_p(rel));
  final same = f.existsSync() && _eq(f.readAsBytesSync(), bytes);
  if (same) return;
  if (_check) {
    _stale.add(rel);
    return;
  }
  f.parent.createSync(recursive: true);
  f.writeAsBytesSync(bytes);
  stdout.writeln('  wrote $rel');
}

void _mirror(String from, String to, bool Function(String) keep) {
  final src = Directory(_p(from)).listSync().whereType<File>().where((f) => keep(_name(f))).toList()
    ..sort((a, b) => _name(a).compareTo(_name(b)));
  final names = src.map(_name).toSet();
  for (final f in src) {
    _emitBytes('$to/${_name(f)}', f.readAsBytesSync());
  }
  final dest = Directory(_p(to));
  if (dest.existsSync()) {
    for (final f in dest.listSync().whereType<File>()) {
      if (keep(_name(f)) && !names.contains(_name(f))) {
        if (_check) {
          _stale.add('$to/${_name(f)} (should be deleted)');
        } else {
          f.deleteSync();
          stdout.writeln('  deleted $to/${_name(f)}');
        }
      }
    }
  }
}

String _name(FileSystemEntity f) => f.uri.pathSegments.last;

bool _eq(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

// ---------------------------------------------------------------- helpers

String _camel(String name) {
  final parts = name.split(RegExp(r'[-_.]'));
  final b = StringBuffer(parts.first);
  for (final p in parts.skip(1)) {
    if (p.isEmpty) continue;
    b.write(p[0].toUpperCase() + p.substring(1));
  }
  var s = b.toString();
  if (RegExp(r'^[0-9]').hasMatch(s)) s = 'v$s';
  return s;
}

/// `#rgb`, `#rrggbb` or `#rrggbbaa` (CSS order) -> `0xAARRGGBB`.
String _argb(String hex) {
  var h = hex.replaceFirst('#', '').toUpperCase();
  if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
  final rgb = h.substring(0, 6);
  final a = h.length == 8 ? h.substring(6, 8) : 'FF';
  return '0x$a$rgb';
}

double _px(Object v) => double.parse(v.toString().replaceAll(RegExp(r'[a-z%]+$'), ''));
int _ms(String v) => int.parse(v.replaceAll('ms', ''));

String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : _trim(v.toStringAsFixed(3));
String _trim(String s) => s.contains('.') ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '') : s;

List<Map<String, dynamic>> _list(Map<String, dynamic> t, String family) =>
    ((t[family] as Map<String, dynamic>?)?['tokens'] as List? ?? const []).cast<Map<String, dynamic>>();

List<String> _themes(Map<String, dynamic> t) =>
    ((t['color'] as Map)['themes'] as List).map((e) => (e as Map)['id'] as String).toList();

String _themed(Map<String, dynamic> token, String theme, String first) {
  final v = token['value'];
  if (v is String) return v;
  final m = v as Map<String, dynamic>;
  return (m[theme] ?? m[first]) as String;
}

String _doc(Object? usage, {String indent = '  '}) =>
    usage == null ? '' : '$indent/// ${usage.toString().replaceAll('\n', ' ')}\n';

/// `0 8px 24px rgba(0,0,0,0.45)` -> BoxShadow source.
String _shadow(String css) {
  final m = RegExp(r'^\s*(-?[\d.]+)(?:px)?\s+(-?[\d.]+)(?:px)?\s+([\d.]+)(?:px)?(?:\s+(-?[\d.]+)(?:px)?)?\s+rgba?\(([^)]*)\)\s*$')
      .firstMatch(css);
  if (m == null) throw FormatException('Unsupported shadow: $css');
  final c = m.group(5)!.split(',').map((s) => s.trim()).toList();
  final a = c.length > 3 ? double.parse(c[3]) : 1.0;
  final spread = m.group(4);
  return 'BoxShadow(offset: Offset(${_num(_px(m.group(1)!))}, ${_num(_px(m.group(2)!))}), '
      'blurRadius: ${_num(_px(m.group(3)!))}, '
      '${spread != null ? 'spreadRadius: ${_num(_px(spread))}, ' : ''}'
      'color: Color.fromRGBO(${c[0]}, ${c[1]}, ${c[2]}, ${_num(a)}))';
}

const _fontFamilies = {'display': 'BricolageGrotesque', 'sans': 'Figtree', 'mono': 'JetBrainsMono'};

// ---------------------------------------------------------------- Dart

String _dart(Map<String, dynamic> t) {
  final themes = _themes(t);
  final first = themes.first;
  final colors = _list(t, 'color');
  final shadows = _list(t, 'shadow');
  final b = StringBuffer()
    ..writeln('// GENERATED by tool/generate.dart from design/tokens.json. Do not edit by hand.')
    ..writeln('// ignore_for_file: public_member_api_docs, lines_longer_than_80_chars')
    ..writeln()
    ..writeln("import 'package:material_ui/material_ui.dart';")
    ..writeln()
    ..writeln('/// Version of `design/tokens.json` these values come from.')
    ..writeln("const String joachimTokensName = '${t['name']}';")
    ..writeln('const int joachimTokensVersion = ${t['version']};')
    ..writeln();

  // ---- themed tokens: ThemeExtension
  final fields = <String, String>{}; // name -> type
  for (final c in colors) {
    fields[_camel(c['name'] as String)] = 'Color';
  }
  for (final s in shadows) {
    fields[_camel(s['name'] as String)] = 'List<BoxShadow>';
  }

  b
    ..writeln('/// Every themed token of the Joachim design system (colors and shadows).')
    ..writeln('///')
    ..writeln('/// Read it with `context.jo` (or `Theme.of(context).extension<JoachimTokens>()!`).')
    ..writeln('@immutable')
    ..writeln('class JoachimTokens extends ThemeExtension<JoachimTokens> {')
    ..writeln('  const JoachimTokens({')
    ..writeln('    required this.brightness,');
  for (final f in fields.keys) {
    b.writeln('    required this.$f,');
  }
  b
    ..writeln('  });')
    ..writeln()
    ..writeln('  final Brightness brightness;');
  for (final c in colors) {
    b
      ..write(_doc(c['usage']))
      ..writeln('  final Color ${_camel(c['name'] as String)};');
  }
  for (final s in shadows) {
    b
      ..write(_doc(s['usage']))
      ..writeln('  final List<BoxShadow> ${_camel(s['name'] as String)};');
  }
  b.writeln();

  for (final theme in themes) {
    final themeName = ((t['color'] as Map)['themes'] as List)
        .cast<Map>()
        .firstWhere((e) => e['id'] == theme)['name'];
    b
      ..writeln('  /// Theme "$themeName" (`$theme`).${theme == first ? ' Reference theme.' : ''}')
      ..writeln('  static const JoachimTokens ${_camel(theme)} = JoachimTokens(')
      ..writeln('    brightness: Brightness.${theme == 'light' ? 'light' : 'dark'},');
    for (final c in colors) {
      b.writeln('    ${_camel(c['name'] as String)}: Color(${_argb(_themed(c, theme, first))}),');
    }
    for (final s in shadows) {
      final parts = _themed(s, theme, first).split(RegExp(r',(?![^(]*\))'));
      b.writeln('    ${_camel(s['name'] as String)}: [${parts.map(_shadow).join(', ')}],');
    }
    b
      ..writeln('  );')
      ..writeln();
  }

  // copyWith
  b
    ..writeln('  @override')
    ..writeln('  JoachimTokens copyWith({')
    ..writeln('    Brightness? brightness,');
  fields.forEach((n, ty) => b.writeln('    $ty? $n,'));
  b
    ..writeln('  }) {')
    ..writeln('    return JoachimTokens(')
    ..writeln('      brightness: brightness ?? this.brightness,');
  fields.forEach((n, ty) => b.writeln('      $n: $n ?? this.$n,'));
  b
    ..writeln('    );')
    ..writeln('  }')
    ..writeln()
    ..writeln('  @override')
    ..writeln('  JoachimTokens lerp(covariant JoachimTokens? other, double t) {')
    ..writeln('    if (other == null) return this;')
    ..writeln('    return JoachimTokens(')
    ..writeln('      brightness: t < 0.5 ? brightness : other.brightness,');
  fields.forEach((n, ty) {
    if (ty == 'Color') {
      b.writeln('      $n: Color.lerp($n, other.$n, t)!,');
    } else {
      b.writeln('      $n: BoxShadow.lerpList($n, other.$n, t)!,');
    }
  });
  b
    ..writeln('    );')
    ..writeln('  }')
    ..writeln('}')
    ..writeln();

  // ---- spacing / radius / duration
  void constants(String cls, String doc, String family, String prefix, String type, String Function(Object) value) {
    final list = _list(t, family);
    if (list.isEmpty) return;
    final note = (t[family] as Map)['note'];
    b
      ..writeln('/// $doc${note != null ? '\n///\n/// $note' : ''}')
      ..writeln('abstract final class $cls {');
    for (final e in list) {
      final name = _camel((e['name'] as String).replaceFirst(prefix, ''));
      b
        ..write(_doc(e['usage']))
        ..writeln('  static const $type $name = ${value(e['value'] as Object)};');
    }
    b
      ..writeln('}')
      ..writeln();
  }

  constants('JoachimSpace', 'Spacing scale (4px grid). `space-4` -> `JoachimSpace.s4`.', 'spacing', 'space-', 'double',
      (v) => _num(_px(v)));
  // rename sN for readability
  final spaceSrc = b.toString().replaceAllMapped(
      RegExp(r'static const double (v\d+) ='), (m) => 'static const double s${m.group(1)!.substring(1)} =');
  b
    ..clear()
    ..write(spaceSrc);
  constants('JoachimRadius', 'Corner radii.', 'radius', 'radius-', 'double', (v) => _num(_px(v)));
  constants('JoachimDurations', 'Motion durations.', 'duration', 'duration-', 'Duration',
      (v) => 'Duration(milliseconds: ${_ms(v.toString())})');

  // ---- typography
  final type = t['type'] as Map<String, dynamic>;
  b
    ..writeln('/// Font families bundled with the package.')
    ..writeln('abstract final class JoachimFonts {')
    ..writeln("  static const String package = 'joachim_ui';");
  _fontFamilies.forEach((k, v) => b.writeln("  static const String $k = '$v';"));
  b
    ..writeln('}')
    ..writeln()
    ..writeln('/// Text styles of the type scale, without color (the theme supplies it).')
    ..writeln('abstract final class JoachimTypeScale {');
  for (final g in (type['groups'] as List).cast<Map<String, dynamic>>()) {
    final fam = _fontFamilies[g['family']]!;
    for (final s in (g['styles'] as List).cast<Map<String, dynamic>>()) {
      final size = _px(s['fontSize'] as Object);
      final lh = _px(s['lineHeight'] as Object);
      final ls = s['letterSpacing'];
      double? lsPx;
      if (ls != null) {
        final str = ls.toString();
        lsPx = str.endsWith('em') ? _px(str.replaceAll('em', '')) * size : _px(str);
      }
      b
        ..write(_doc('${s['usage'] ?? ''} ${size.toStringAsFixed(0)}/${lh.toStringAsFixed(0)}, weight ${s['fontWeight']}.'))
        ..writeln('  static const TextStyle ${_camel(s['name'] as String)} = TextStyle(')
        ..writeln("    fontFamily: '$fam',")
        ..writeln("    package: 'joachim_ui',")
        ..writeln('    fontSize: ${_num(size)},')
        ..writeln('    height: ${_num(lh / size)},')
        ..writeln('    fontWeight: FontWeight.w${s['fontWeight']},');
      if (lsPx != null) b.writeln('    letterSpacing: ${_num(lsPx)},');
      b.writeln('  );');
    }
  }
  b.writeln('}');
  return b.toString();
}

// ---------------------------------------------------------------- CSS

String _css(Map<String, dynamic> t) {
  final themes = _themes(t);
  final first = themes.first;
  final b = StringBuffer()
    ..writeln('/* ${t['name']} — generated from design/tokens.json by tool/generate.dart. Do not edit. */')
    ..writeln('/* Usage: <link rel="stylesheet" href="joachim-tokens.css">, then data-theme="dark|light" on <html>. */')
    ..writeln();

  void block(String selector, String theme) {
    b.writeln('$selector {');
    for (final c in _list(t, 'color')) {
      b.writeln('  --${c['name']}: ${_themed(c, theme, first)};');
    }
    for (final s in _list(t, 'shadow')) {
      b.writeln('  --${s['name']}: ${_themed(s, theme, first)};');
    }
    if (theme == first) {
      for (final fam in ['spacing', 'radius', 'duration']) {
        for (final e in _list(t, fam)) {
          b.writeln('  --${e['name']}: ${e['value']};');
        }
      }
      final families = (t['type'] as Map)['families'] as Map;
      families.forEach((k, v) => b.writeln('  --font-$k: $v;'));
      b.writeln('  color-scheme: ${theme == 'light' ? 'light' : 'dark'};');
    } else {
      b.writeln('  color-scheme: ${theme == 'light' ? 'light' : 'dark'};');
    }
    b
      ..writeln('}')
      ..writeln();
  }

  block(':root, [data-theme="$first"]', first);
  for (final th in themes.skip(1)) {
    block('[data-theme="$th"]', th);
    b
      ..writeln('@media (prefers-color-scheme: $th) {')
      ..writeln('  :root:not([data-theme]) {');
    for (final c in _list(t, 'color')) {
      b.writeln('    --${c['name']}: ${_themed(c, th, first)};');
    }
    for (final s in _list(t, 'shadow')) {
      b.writeln('    --${s['name']}: ${_themed(s, th, first)};');
    }
    b
      ..writeln('    color-scheme: $th;')
      ..writeln('  }')
      ..writeln('}')
      ..writeln();
  }
  return b.toString();
}
