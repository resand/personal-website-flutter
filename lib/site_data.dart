import 'dart:convert';
import 'dart:io';

/// `content/` is the single source of truth: `site.json` holds what every language shares
/// (theme, links, section order) and `es.json` / `en.json` hold the texts.
Map<String, dynamic> _read(String file) => jsonDecode(File('content/$file').readAsStringSync()) as Map<String, dynamic>;

class SiteLang {
  const SiteLang(this.code, this.path);
  final String code;
  final String path;
}

const spanish = SiteLang('es', '/');
const english = SiteLang('en', '/en');

final site = _read('site.json');
final Map<String, Map<String, dynamic>> _configs = {};

/// Shared config with the language file merged on top (the language file wins).
Map<String, dynamic> configFor(SiteLang lang) =>
    _configs.putIfAbsent(lang.code, () => _merge(site, _read('${lang.code}.json')));

Map<String, dynamic> _merge(Map<String, dynamic> base, Map<String, dynamic> over) => {
  ...base,
  for (final MapEntry(:key, :value) in over.entries)
    key: value is Map<String, dynamic> && base[key] is Map<String, dynamic> ? _merge(base[key], value) : value,
};

String get baseUrl => site['base_url'] as String;
String urlFor(SiteLang lang) => lang.path == '/' ? '$baseUrl/' : '$baseUrl${lang.path}';
