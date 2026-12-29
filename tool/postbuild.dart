/// Last step of `make build`: moves the 404 page where Firebase expects it, keeps it out of the
/// sitemap, minifies HTML/CSS and writes llms.txt.
library;

import 'dart:io';

import 'package:personal_website/blog.dart';
import 'package:personal_website/site_data.dart';

const _out = 'build/jaspr';

void _edit(String path, String Function(String) change) {
  final file = File('$_out/$path');
  file.writeAsStringSync(change(file.readAsStringSync()));
}

/// A line break becomes one space, which HTML and CSS treat the same way. Inline scripts must end
/// statements with `;` and avoid `//` comments.
String _oneLine(String s) => s.trim().replaceAll(RegExp(r'\s*\n\s*'), ' ');

Future<void> main() async {
  // Firebase serves /404.html for unknown URLs.
  File('$_out/404/index.html').renameSync('$_out/404.html');
  Directory('$_out/404').deleteSync();
  _edit('sitemap.xml', (s) => s.replaceAll(RegExp(r'\s*<url>\s*<loc>[^<]*/404</loc>.*?</url>', dotAll: true), ''));

  // ponytail: whitespace and comments only; Brotli does the rest, so a real minifier saves < 0.5 KB more.
  for (final page in ['index.html', 'en/index.html', '404.html']) {
    _edit(page, (s) => _oneLine(s.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '')));
  }
  _edit('styles.css', (s) => _oneLine(s.replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')));
  // Line breaks stay in the script: joining lines is only safe with a real JS parser.
  _edit('site.js', (s) => s.replaceAll(RegExp(r'^\s*(//.*)?\n|^[ \t]+', multiLine: true), ''));

  await _writeLlms();
}

/// https://llmstxt.org profile from the English config, so it never drifts from the site.
Future<void> _writeLlms() async {
  await loadPosts();
  final c = configFor(english);
  final info = c['personal_info'] as Map<String, dynamic>;
  final layout = c['layout'] as Map<String, dynamic>;
  final titles = layout['section_titles'] as Map<String, dynamic>;
  List<Map<String, dynamic>> list(Object? v) => (v as List).cast<Map<String, dynamic>>();
  String line(Object? v) => '$v'.replaceAll(RegExp(r'\s+'), ' ').trim();
  String abs(Object? u) => '$u'.startsWith('http') ? '$u' : baseUrl;

  final out = StringBuffer()
    ..writeln('# ${info['name']}')
    ..writeln('\n> ${line(info['title'])}. ${line(info['short_bio'])}')
    ..writeln('\n${line(info['bio'])}')
    ..writeln('\n- ${line(info['location'])}')
    ..writeln('- [English]($baseUrl${english.path})')
    ..writeln('- [Español]($baseUrl${spanish.path})');

  out.writeln('\n## ${titles['projects']}\n');
  for (final p in list(c['projects'])) {
    final store = (p['store_links'] as Map<String, dynamic>?)?.values.whereType<String>().where((u) => u.isNotEmpty);
    final url = '${p['url'] ?? ''}'.isNotEmpty ? p['url'] : (store?.firstOrNull ?? baseUrl);
    out.writeln('- [${line(p['name'])}](${abs(url)}): ${line(p['description'])}');
  }
  out.writeln('\n## ${titles['experience']}\n');
  for (final e in list(c['experience'])) {
    out.writeln('- **${line(e['position'])}, ${line(e['company'])}** (${line(e['duration'])}): ${line(e['description'])}');
  }
  out.writeln('\n## ${titles['skills']}\n');
  for (final s in list((c['skills'] as Map<String, dynamic>)['categories'])) {
    out.writeln('- **${line(s['title'])}**: ${list(s['skills']).map((x) => x['name']).join(', ')}');
  }
  out.writeln('\n## ${titles['education']}\n');
  for (final e in list(c['education'])) {
    out.writeln('- ${line(e['degree'])}, ${line(e['institution'])} (${line(e['duration'])})');
  }
  if (posts.isNotEmpty) {
    out.writeln('\n## ${titles['blog'] ?? (layout['navigation_labels'] as Map)['blog']}\n');
    for (final p in posts) {
      out.writeln('- [${line(p.title)}](${p.url})');
    }
  }
  out.writeln('\n## ${titles['contact']}\n');
  for (final s in list(c['social_links'])) {
    out.writeln('- [${s['platform']}](${s['url']})');
  }
  File('$_out/llms.txt').writeAsStringSync('$out');
}
