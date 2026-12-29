import 'dart:convert';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'blog.dart';
import 'site_data.dart';

typedef J = Map<String, dynamic>;

Component _t(String s) => Component.text(s);
List<J> _list(Object? o) => (o as List? ?? const []).cast<J>();
Component _ext(String href, String label, {String? cls}) =>
    a(href: href, target: Target.blank, attributes: {'rel': 'noopener'}, classes: cls, [_t(label)]);

/// One fully pre-rendered page (one language). All content comes from the JSON config.
class SitePage extends StatelessComponent {
  const SitePage(this.lang, {super.key});
  final SiteLang lang;

  @override
  Component build(BuildContext context) {
    final c = configFor(lang);
    final layout = c['layout'] as J;
    final other = lang.code == 'es' ? english : spanish;
    final order = (layout['section_order'] as List).cast<String>();
    bool show(String k) => layout['show_${k}_section'] != false;
    final labels = layout['navigation_labels'] as J;
    final ui = layout['ui_texts'] as J;

    return Component.fragment([
      Document.html(attributes: {'lang': lang.code}),
      _head(c, other),
      header(classes: 'nav', [
        nav([
          for (final k in order)
            if (k != 'hero' && show(k) && labels[k] != null) a(href: '#$k', [_t(labels[k] as String)]),
          div(classes: 'tools', [
            button(
              classes: 'theme-toggle',
              attributes: {
                'type': 'button',
                'title': '${ui['theme_tooltip']}',
                'data-labels': '${ui['theme_auto']}|${ui['theme_light']}|${ui['theme_dark']}',
              },
              [_t('${ui['theme_auto']}')],
            ),
            a(
              href: other.path,
              attributes: {'hreflang': other.code, 'lang': other.code},
              classes: 'lang',
              [_t(other.code.toUpperCase())],
            ),
          ]),
        ]),
      ]),
      main_([
        for (final k in order)
          if (show(k)) ?_section(k, c),
      ]),
      _footer(c),
    ]);
  }

  Component _head(J c, SiteLang other) {
    final meta = c['meta'] as J;
    final info = c['personal_info'] as J;
    final url = urlFor(lang);
    final image = info['avatar_url'] as String;
    final og = {
      'og:type': 'website',
      'og:url': url,
      'og:title': meta['title'],
      'og:description': meta['description'],
      'og:image': image,
      'og:site_name': meta['site_name'],
      'og:locale': meta['locale'],
      'twitter:title': meta['title'],
      'twitter:description': meta['description'],
      'twitter:image': image,
      'twitter:creator': meta['twitter_handle'],
    };
    final theme = c['theme'] as J;
    final ld = {
      '@context': 'https://schema.org',
      '@type': 'Person',
      'name': info['name'],
      'jobTitle': info['title'],
      'description': meta['structured_description'],
      'url': baseUrl,
      'image': image,
      'address': {'@type': 'PostalAddress', 'addressLocality': meta['city'], 'addressCountry': meta['country']},
      'sameAs': [for (final s in _list(c['social_links'])) s['url']],
      'knowsAbout': [
        for (final cat in _list((c['skills'] as J)['categories']))
          for (final s in _list(cat['skills'])) s['name'],
      ],
    };
    return Document.head(
      title: meta['title'] as String,
      meta: {
        'description': meta['description'] as String,
        'keywords': meta['keywords'] as String,
        'author': info['name'] as String,
        'robots': 'index, follow',
        'twitter:card': 'summary_large_image',
        'theme-color': (theme['light_colors'] as J)['primary'] as String,
      },
      children: [
        link(rel: 'canonical', href: url),
        link(rel: 'alternate', href: urlFor(spanish), attributes: {'hreflang': 'es'}),
        link(rel: 'alternate', href: urlFor(english), attributes: {'hreflang': 'en'}),
        link(rel: 'alternate', href: urlFor(spanish), attributes: {'hreflang': 'x-default'}),
        for (final e in og.entries)
          Component.element(tag: 'meta', attributes: {'property': e.key, 'content': '${e.value}'}),
        link(rel: 'icon', href: '/icons/favicon.svg', attributes: {'type': 'image/svg+xml'}),
        link(rel: 'icon', href: '/icons/favicon-96x96.png', attributes: {'sizes': '96x96', 'type': 'image/png'}),
        link(rel: 'apple-touch-icon', href: '/icons/apple-touch-icon.png'),
        link(rel: 'manifest', href: '/icons/site.webmanifest'),
        link(
          rel: 'stylesheet',
          href:
              'https://fonts.googleapis.com/css2?family=${(theme['font_family'] as String).replaceAll(' ', '+')}:wght@400;600;700&display=swap',
        ),
        link(rel: 'stylesheet', href: '/styles.css'),
        Component.element(tag: 'style', children: [RawText(_themeCss(theme))]),
        Component.element(
          tag: 'script',
          attributes: {'type': 'application/ld+json'},
          children: [RawText(jsonEncode(ld).replaceAll('<', r'\u003c'))],
        ),
        Component.element(
          tag: 'script',
          children: [
            RawText("try{var t=localStorage.getItem('theme');if(t)document.documentElement.dataset.theme=t}catch(e){}"),
          ],
        ),
        Component.element(tag: 'script', attributes: {'src': '/site.js', 'defer': ''}),
        _analytics(),
      ],
    );
  }

  Component _analytics() {
    final id = (seo['analytics'] as J)['google_analytics_id'] as String?;
    if (id == null || id.isEmpty) return const Component.fragment([]);
    return Component.fragment([
      Component.element(
        tag: 'script',
        attributes: {'async': '', 'src': 'https://www.googletagmanager.com/gtag/js?id=$id'},
      ),
      Component.element(
        tag: 'script',
        children: [
          RawText(
            "window.dataLayer=window.dataLayer||[];function gtag(){dataLayer.push(arguments)}gtag('js',new Date());gtag('config','$id');",
          ),
        ],
      ),
    ]);
  }

  /// CSS variables built from the theme colors in the JSON (light by default, dark via media query).
  static String _themeCss(J theme) {
    String vars(J colors) => colors.entries.map((e) => '--${e.key.replaceAll('_', '-')}:${e.value};').join();
    final dark = vars(theme['dark_colors'] as J);
    return ':root{--font:"${theme['font_family']}";${vars(theme['light_colors'] as J)}}'
        '@media(prefers-color-scheme:dark){:root:not([data-theme=light]){$dark}}'
        ':root[data-theme=dark]{$dark}';
  }

  Component? _section(String key, J c) {
    final layout = c['layout'] as J;
    final titles = layout['section_titles'] as J;
    final ui = layout['ui_texts'] as J;
    Component wrap(List<Component> children) => section(id: key, classes: 'section', [
      h2([_t(titles[key] as String)]),
      ...children,
    ]);

    switch (key) {
      case 'hero':
        return _hero(c);
      case 'about':
        final info = c['personal_info'] as J;
        final at = layout['about_texts'] as J;
        return wrap([
          p([_t(info['bio'] as String)]),
          dl([
            dt([_t(at['location'] as String)]),
            dd([_t(info['location'] as String)]),
            dt([_t(at['email'] as String)]),
            dd([
              a(href: 'mailto:${info['email']}', [_t(info['email'] as String)]),
            ]),
          ]),
        ]);
      case 'projects':
        return wrap([
          div(classes: 'grid', [for (final p in _list(c['projects'])) _project(p, ui)]),
        ]);
      case 'skills':
        return wrap([
          for (final cat in _list((c['skills'] as J)['categories']))
            div(classes: 'skill-cat', [
              h3([_t(cat['title'] as String)]),
              ul(classes: 'chips', [
                for (final s in _list(cat['skills'])) li([_t('${s['name']} · ${s['level']}')]),
              ]),
            ]),
        ]);
      case 'experience':
        return wrap([
          for (final e in _list(c['experience']))
            article(classes: 'card timeline', [
              h3([_t('${e['position']} · ${e['company']}')]),
              p(classes: 'muted', [_t('${e['duration']} — ${e['location']}')]),
              p([_t(e['description'] as String)]),
              if (e['highlights'] != null)
                ul([
                  for (final h in (e['highlights'] as List)) li([_t('$h')]),
                ]),
              ul(classes: 'chips', [
                for (final t in (e['technologies'] as List)) li([_t('$t')]),
              ]),
            ]),
        ]);
      case 'volunteering':
        return wrap([
          for (final v in _list(c['volunteering']))
            article(classes: 'card', [
              h3([_t('${v['role']} · ${v['organization']}')]),
              p(classes: 'muted', [_t(v['duration'] as String)]),
              p([_t(v['description'] as String)]),
              if (v['impact'] != null)
                p([
                  strong([_t('${ui['impact_label']} ')]),
                  _t(v['impact'] as String),
                ]),
              if (v['website'] != null) p([_ext(v['website'] as String, '${ui['view_organization']}')]),
            ]),
        ]);
      case 'education':
        return wrap([
          for (final e in _list(c['education']))
            article(classes: 'card', [
              h3([_t(e['degree'] as String)]),
              p(classes: 'muted', [_t('${e['institution']} · ${e['duration']}')]),
            ]),
        ]);
      case 'certifications':
        return wrap([
          ul([
            for (final x in (c['certifications'] as List)) li([_t('$x')]),
          ]),
        ]);
      case 'contact':
        final ct = layout['contact_texts'] as J;
        final info = c['personal_info'] as J;
        return section(id: 'contact', classes: 'section', [
          h2([_t(ct['lets_connect'] as String)]),
          p([_t(ct['project_description'] as String)]),
          p([
            a(href: 'mailto:${info['email']}', classes: 'btn', [_t(ct['send_message'] as String)]),
          ]),
          p([_t(ct['follow_social'] as String)]),
          _social(c),
        ]);
      case 'blog':
        return _blog(c, titles[key] as String, ui);
      default:
        return null;
    }
  }

  Component _blog(J c, String title, J ui) {
    final b = c['blog_config'] as J;
    final months = (ui['month_names'] as List).cast<String>();
    return section(id: 'blog', classes: 'section', [
      h2([_t(title)]),
      p(classes: 'muted', [_t(b['section_description'] as String)]),
      if (posts.isEmpty) p([_t(b['empty_message'] as String)]),
      div(classes: 'grid', [
        for (final x in posts)
          article(classes: 'card project', [
            if (x.image != null) img(src: x.image!, alt: x.title, attributes: {'loading': 'lazy'}),
            h3([_ext(x.url, x.title, cls: 'plain')]),
            p(classes: 'muted', [
              _t('${months[x.date.month - 1]} ${x.date.day}, ${x.date.year} · ${x.minutes} ${ui['min_read_text']}'),
            ]),
            p([_t(x.summary)]),
          ]),
      ]),
      p([
        _ext(
          'https://medium.com/@${(b['sources'] as List).first['username']}',
          b['view_all_text'] as String,
          cls: 'btn ghost',
        ),
      ]),
    ]);
  }

  Component _social(J c) {
    final labels = ((c['layout'] as J)['ui_texts'] as J)['social_labels'] as J;
    return ul(classes: 'chips', [
      for (final s in _list(c['social_links']))
        li([_ext(s['url'] as String, '${labels[s['platform']] ?? s['platform']}')]),
    ]);
  }

  Component _hero(J c) {
    final info = c['personal_info'] as J;
    final layout = c['layout'] as J;
    final ht = layout['hero_texts'] as J;
    return section(id: 'hero', classes: 'hero', [
      img(src: info['avatar_url'] as String, alt: info['name'] as String, classes: 'avatar', width: 160, height: 160),
      p(classes: 'muted', [_t(ht['greeting'] as String)]),
      h1([_t(info['name'] as String)]),
      p(classes: 'title', [_t(info['title'] as String)]),
      p([_t(info['subtitle'] as String)]),
      ul(classes: 'chips stats', [
        li([
          strong([_t('${info['years_of_experience']}')]),
          _t(' ${(layout['section_titles'] as J)['years_experience']}'),
        ]),
        li([_t('📍 ${info['location']}')]),
      ]),
      p([
        a(href: '#contact', classes: 'btn', [_t(ht['contact_button'] as String)]),
        a(href: '#projects', classes: 'btn ghost', [_t(ht['projects_button'] as String)]),
      ]),
    ]);
  }

  Component _project(J pr, J ui) {
    final store = pr["store_links"] as J?;
    return article(classes: 'card project', [
      if (pr['image_url'] != null)
        img(
          src: '${pr['image_url']}'.startsWith('http') ? '${pr['image_url']}' : '/${pr['image_url']}',
          alt: pr['name'] as String,
          attributes: {'loading': 'lazy'},
        ),
      if (pr['featured'] == true) span(classes: 'badge', [_t('${ui['featured_badge']}')]),
      h3([_t(pr['name'] as String)]),
      p([_t(pr['description'] as String)]),
      ul(classes: 'chips', [
        for (final t in (pr['technologies'] as List)) li([_t('$t')]),
      ]),
      div(classes: 'links', [
        if (pr['url'] != null) _ext(pr['url'] as String, '${ui['code_button']}', cls: 'btn'),
        if (store != null)
          for (final e in store.entries)
            if (e.value != null)
              _ext(e.value as String, e.key == 'ios' ? 'App Store' : 'Google Play', cls: 'btn ghost'),
      ]),
    ]);
  }

  Component _footer(J c) {
    final f = c['footer'] as J;
    final info = c['personal_info'] as J;
    return footer([
      p([_t(f['tagline'] as String)]),
      _social(c),
      p(classes: 'muted', [_t('© ${DateTime.now().year} ${info['name']}. ${f['copyright_text']}.')]),
    ]);
  }
}
