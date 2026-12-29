import 'dart:convert';
import 'dart:io';

/// Loads the JSON content shipped in `content/` (the single source of truth for texts and colors).
Map<String, dynamic> _read(String file) => jsonDecode(File('content/$file').readAsStringSync()) as Map<String, dynamic>;

class SiteLang {
  const SiteLang(this.code, this.path, this.file);
  final String code;
  final String path;
  final String file;
}

const spanish = SiteLang('es', '/', 'website_config_default.json');
const english = SiteLang('en', '/en', 'website_config_english.json');

final seo = _read('seo_config.json');
final Map<String, Map<String, dynamic>> _configs = {};

Map<String, dynamic> configFor(SiteLang lang) => _configs.putIfAbsent(lang.code, () => _read(lang.file));

String get baseUrl => seo['site_info']['base_url'] as String;
String urlFor(SiteLang lang) => lang.path == '/' ? '$baseUrl/' : '$baseUrl${lang.path}';
