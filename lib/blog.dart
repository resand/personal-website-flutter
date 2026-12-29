import 'dart:convert';
import 'dart:io';

import 'site_data.dart';

class Post {
  Post(this.title, this.url, this.date, this.summary, this.image, this.minutes, this.tags);
  final String title, url, summary;
  final String? image;
  final DateTime date;
  final int minutes;
  final List<String> tags;
}

/// Posts fetched once at build time (the site is rebuilt on every deploy).
List<Post> posts = const [];

final _cdata = RegExp(r'<!\[CDATA\[(.*?)\]\]>', dotAll: true);
String _unwrap(String s) => _cdata.firstMatch(s)?.group(1) ?? s;
String _tag(String item, String tag) =>
    RegExp('<$tag[^>]*>(.*?)</$tag>', dotAll: true).firstMatch(item)?.group(1)?.trim() ?? '';
String _text(String html) => html
    .replaceAll(RegExp(r'<[^>]*>'), ' ')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
DateTime _date(String rfc822) {
  final m = RegExp(r'(\d+) (\w{3}) (\d{4})').firstMatch(rfc822);
  if (m == null) return DateTime.now();
  return DateTime.utc(int.parse(m[3]!), _months.indexOf(m[2]!) + 1, int.parse(m[1]!));
}

Future<void> loadPosts() async {
  final blog = configFor(spanish)['blog_config'] as Map<String, dynamic>;
  final all = <Post>[];
  for (final src in (blog['sources'] as List).cast<Map<String, dynamic>>().where((s) => s['enabled'] == true)) {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
      final req = await client.getUrl(Uri.parse(src['rss_url'] as String));
      req.headers.set('User-Agent', 'Mozilla/5.0');
      final res = await req.close().timeout(const Duration(seconds: 20));
      final xml = await res.transform(utf8.decoder).join();
      for (final m in RegExp(r'<item>(.*?)</item>', dotAll: true).allMatches(xml)) {
        final item = m[1]!;
        final content = _unwrap(_tag(item, 'content:encoded'));
        final link = _unwrap(_tag(item, 'link')).split('?').first;
        final body = _text(content);
        final firstP = _text(RegExp(r'<p>(.*?)</p>', dotAll: true).firstMatch(content)?.group(1) ?? '');
        all.add(
          Post(
            _text(_unwrap(_tag(item, 'title'))),
            link,
            _date(_tag(item, 'pubDate')),
            firstP.length > 220 ? '${firstP.substring(0, 217)}…' : firstP,
            RegExp('<img[^>]+src=["\']([^"\']+)["\']').firstMatch(content)?.group(1),
            (body.split(' ').length / 200).ceil().clamp(1, 99),
            [for (final c in RegExp(r'<category>(.*?)</category>', dotAll: true).allMatches(item)) _unwrap(c[1]!)],
          ),
        );
      }
    } catch (e) {
      stderr.writeln('Blog source ${src['name']} skipped: $e');
    }
  }
  all.sort((a, b) => b.date.compareTo(a.date));
  posts = all.take(blog['max_posts_to_show'] as int).toList();
  stderr.writeln('Blog: ${posts.length} posts');
}
