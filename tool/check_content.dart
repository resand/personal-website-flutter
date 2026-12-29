/// Fails when the ES and EN config files drift apart (missing keys, different list lengths or links)
/// or when a referenced local image does not exist. Run with `make check`.
library;

import 'dart:convert';
import 'dart:io';

/// Links and flags are facts, not translations: they must match in both languages.
final _facts = RegExp(r'\.(url|website|featured)$|\.store_links\.');

void diff(Object? a, Object? b, String path, List<String> errors) {
  if (a is Map && b is Map) {
    for (final k in {...a.keys, ...b.keys}) {
      if (!a.containsKey(k)) {
        errors.add('$path.$k missing in ES');
      } else if (!b.containsKey(k)) {
        errors.add('$path.$k missing in EN');
      } else {
        diff(a[k], b[k], '$path.$k', errors);
      }
    }
  } else if (a is List && b is List) {
    if (a.length != b.length) errors.add('$path length ${a.length} (ES) != ${b.length} (EN)');
    for (var i = 0; i < a.length && i < b.length; i++) {
      diff(a[i], b[i], '$path[$i]', errors);
    }
  } else if (a.runtimeType != b.runtimeType) {
    errors.add('$path type ${a.runtimeType} != ${b.runtimeType}');
  } else if (a != b && _facts.hasMatch(path)) {
    errors.add('$path differs: $a (ES) != $b (EN)');
  }
}

void images(Object? n, String path, List<String> errors) {
  if (n is Map) {
    n.forEach((k, v) => images(v, '$path.$k', errors));
  } else if (n is List) {
    for (var i = 0; i < n.length; i++) {
      images(n[i], '$path[$i]', errors);
    }
  } else if (n is String && path.endsWith('_url') && n.startsWith('images/') && !File('web/$n').existsSync()) {
    errors.add('$path -> web/$n not found');
  }
}

void main() {
  final es = jsonDecode(File('content/es.json').readAsStringSync());
  final en = jsonDecode(File('content/en.json').readAsStringSync());
  final errors = <String>[];
  diff(es, en, r'$', errors);
  images(jsonDecode(File('content/site.json').readAsStringSync()), 'site', errors);
  images(es, 'es', errors);
  images(en, 'en', errors);
  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exit(1);
  }
  stdout.writeln('content OK');
}
