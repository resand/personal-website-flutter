/// Fails when the ES and EN config files drift apart (missing keys, different list lengths)
/// or when a referenced local image does not exist. Run with `make check`.
library;

import 'dart:convert';
import 'dart:io';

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
  final es = jsonDecode(File('content/website_config_default.json').readAsStringSync());
  final en = jsonDecode(File('content/website_config_english.json').readAsStringSync());
  final errors = <String>[];
  diff(es, en, r'$', errors);
  images(es, 'es', errors);
  images(en, 'en', errors);
  if (errors.isNotEmpty) {
    stderr.writeln(errors.join('\n'));
    exit(1);
  }
  stdout.writeln('content OK');
}
