/// Writes build/jaspr/llms.txt (https://llmstxt.org) from the English config, so AI assistants
/// get a clean Markdown profile that never drifts from the site. Runs in `make build`.
library;

import 'dart:io';

import 'package:personal_website/blog.dart';
import 'package:personal_website/site_data.dart';

Future<void> main() async {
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
  File('build/jaspr/llms.txt').writeAsStringSync('$out');
}
