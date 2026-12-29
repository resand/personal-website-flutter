import 'dart:convert';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'blog.dart';
import 'site_data.dart';

typedef J = Map<String, dynamic>;

Component _t(String s) => Component.text(s);
List<J> _list(Object? o) => (o as List? ?? const []).cast<J>();

/// Font Awesome icon rendered as a CSS mask (inherits the text color).
/// Cache buster: CSS/JS are cached for 7 days, so each build needs new URLs.
final _build = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toRadixString(36);

/// Sections shown as tabs on mobile; the rest go under "More".
const _mainTabs = 4;

const _navIcons = {
  'hero': 'house', 'about': 'user', 'projects': 'folder-open', 'skills': 'gears',
  'experience': 'briefcase', 'volunteering': 'hand-holding-heart', 'education': 'graduation-cap',
  'certifications': 'award', 'blog': 'newspaper', 'contact': 'envelope',
};

/// mailto: link with subject/body prefilled (percent-encoded; '+' would show literally in mail clients).
String _mailto(J info, J ct) =>
    'mailto:${info['email']}?subject=${Uri.encodeComponent(ct['email_subject'] as String)}&body=${Uri.encodeComponent(ct['email_body'] as String)}';

Component _ico(String name, [String? cls]) => span(
  classes: 'ico ${cls ?? ''}'.trim(),
  attributes: {'style': '--i:url(/icons/ui/$name.svg)', 'aria-hidden': 'true'},
  const [],
);

Component _ext(String href, String label, {String? cls, String? icon, bool brand = false}) => a(
  href: href,
  target: Target.blank,
  attributes: {'rel': 'noopener'},
  classes: cls,
  [
    if (icon != null) _ico(icon),
    _t(label),
  ],
);

/// One fully pre-rendered page (one language). All content comes from the JSON config.
class SitePage extends StatelessComponent {
  const SitePage(this.lang, {this.notFound = false, super.key});
  final SiteLang lang;

  /// Renders the bilingual 404 page instead of the site (moved to 404.html by `make build`).
  final bool notFound;

  @override
  Component build(BuildContext context) {
    final c = configFor(lang);
    final layout = c['layout'] as J;
    final info = c['personal_info'] as J;
    final other = lang.code == 'es' ? english : spanish;
    final order = (layout['section_order'] as List).cast<String>();
    bool show(String k) => layout['show_${k}_section'] != false;
    final labels = layout['navigation_labels'] as J;
    final ui = layout['ui_texts'] as J;

    if (notFound) return _notFound(c, other);

    return Component.fragment([
      Document.html(attributes: {'lang': lang.code}),
      _head(c, other),
      a(href: '#main', classes: 'skip', [_t(ui['skip_to_content'] as String)]),
      div(classes: 'scrim', const []),
      header(classes: 'nav', [
        div(classes: 'bar', [
          a(href: lang.path, classes: 'logo', attributes: {'aria-label': info['name'] as String}, [
            img(src: '/${info['logo_light_url']}', alt: info['name'] as String, classes: 'logo-for-light', width: 95, height: 44),
            img(src: '/${info['logo_dark_url']}', alt: '', classes: 'logo-for-dark', width: 95, height: 44),
          ]),
          nav(classes: 'links', [
            for (final (i, k) in order.where((k) => show(k) && labels[k == 'hero' ? 'home' : k] != null).indexed)
              a(
                href: '#$k',
                classes: i < _mainTabs ? null : 'more',
                [_ico(_navIcons[k] ?? 'link'), span([_t(labels[k == 'hero' ? 'home' : k] as String)])],
              ),
            button(
              classes: 'more-btn',
              attributes: {'type': 'button', 'aria-expanded': 'false', 'aria-label': '${ui['more_menu']}'},
              [_ico('ellipsis', 'i-open'), _ico('xmark', 'i-close'), span([_t(ui['more_menu'] as String)])],
            ),
          ]),
          div(classes: 'tools', [
            div(classes: 'seg', attributes: {'role': 'group', 'title': '${ui['language_tooltip']}'}, [
              for (final l in [spanish, english])
                l == lang
                    ? span(classes: 'on', attributes: {'aria-current': 'true'}, [_t(l.code.toUpperCase())])
                    : a(
                        href: l.path,
                        attributes: {'hreflang': l.code, 'aria-label': '${l.code.toUpperCase()} · ${ui['language_tooltip']}'},
                        [_t(l.code.toUpperCase())],
                      ),
            ]),
            div(classes: 'seg theme-seg', attributes: {'role': 'group', 'aria-label': '${ui['theme_tooltip']}'}, [
              for (final (mode, icon, key) in [('light', 'sun', 'theme_light'), ('dark', 'moon', 'theme_dark'), ('auto', 'circle-half-stroke', 'theme_auto')])
                button(
                  attributes: {
                    'type': 'button',
                    'data-theme-set': mode,
                    'aria-pressed': 'false',
                    'title': '${ui[key]}',
                    'aria-label': '${ui[key]}',
                  },
                  [_ico(icon)],
                ),
            ]),
          ]),
        ]),
      ]),
      main_(id: 'main', [
        for (final k in order)
          if (show(k)) ?_section(k, c),
      ]),
      _footer(c),
      button(
        classes: 'to-top',
        attributes: {'type': 'button', 'aria-label': '${labels['home']}', 'title': '${labels['home']}'},
        [_ico('chevron-up')],
      ),
    ]);
  }

  Component _notFound(J c, SiteLang other) {
    final info = c['personal_info'] as J;
    final texts = [
      for (final l in [lang, other]) ((configFor(l)['layout'] as J)['ui_texts'] as J),
    ];
    return Component.fragment([
      Document.html(attributes: {'lang': lang.code}),
      _head(c, other),
      main_(classes: 'not-found', [
        a(href: '/', classes: 'logo', attributes: {'aria-label': info['name'] as String}, [
          img(src: '/${info['logo_light_url']}', alt: info['name'] as String, classes: 'logo-for-light', width: 95, height: 44),
          img(src: '/${info['logo_dark_url']}', alt: '', classes: 'logo-for-dark', width: 95, height: 44),
        ]),
        p(classes: 'nf-code', [_t('404')]),
        for (final (i, t) in texts.indexed)
          div(classes: 'nf-block', attributes: {'data-l': i == 0 ? lang.code : other.code, 'lang': i == 0 ? lang.code : other.code}, [
            h1([_t(t['not_found_title'] as String)]),
            p(classes: 'muted', [_t(t['not_found_message'] as String)]),
            a(href: i == 0 ? lang.path : other.path, classes: i == 0 ? 'btn' : 'btn ghost', [_ico('house'), _t(t['not_found_home'] as String)]),
          ]),
      ]),
    ]);
  }

  Component _head(J c, SiteLang other) {
    final meta = c['meta'] as J;
    final info = c['personal_info'] as J;
    final url = urlFor(lang);
    final image = ((seo['open_graph'] as J)['image']) as String;
    final avatar = '$baseUrl/${info['avatar_url']}';
    final og = {
      'og:type': 'website',
      'og:url': url,
      'og:title': meta['title'],
      'og:description': meta['description'],
      'og:image': image,
      'og:image:width': '1200',
      'og:image:height': '630',
      'og:image:alt': (seo['open_graph'] as J)['image_alt'],
      'og:site_name': meta['site_name'],
      'og:locale': meta['locale'],
      'twitter:title': meta['title'],
      'twitter:description': meta['description'],
      'twitter:image': image,
      'twitter:image:alt': (seo['twitter'] as J)['image_alt'],
      'twitter:creator': meta['twitter_handle'],
    };
    final theme = c['theme'] as J;
    final person = {
      '@type': 'Person',
      '@id': '$baseUrl/#person',
      'name': info['name'],
      'jobTitle': info['title'],
      'description': meta['structured_description'],
      'url': baseUrl,
      'image': avatar,
      'address': {'@type': 'PostalAddress', 'addressLocality': meta['city'], 'addressCountry': meta['country']},
      'sameAs': [for (final s in _list(c['social_links'])) s['url']],
      'knowsAbout': [
        for (final cat in _list((c['skills'] as J)['categories']))
          for (final s in _list(cat['skills'])) s['name'],
      ],
      'alumniOf': [
        for (final e in _list(c['education'])) {'@type': 'CollegeOrUniversity', 'name': e['institution']},
      ],
    };
    final ld = {
      '@context': 'https://schema.org',
      '@type': 'ProfilePage',
      '@id': '$url#page',
      'url': url,
      'name': meta['title'],
      'inLanguage': lang.code,
      'dateModified': DateTime.now().toUtc().toIso8601String(),
      'isPartOf': {'@type': 'WebSite', '@id': '$baseUrl/#website', 'url': baseUrl, 'name': meta['site_name']},
      'mainEntity': person,
    };
    return Document.head(
      title: meta['title'] as String,
      meta: {
        'description': meta['description'] as String,
        'keywords': meta['keywords'] as String,
        'author': info['name'] as String,
        'robots': notFound ? 'noindex, follow' : 'index, follow',
        'twitter:card': 'summary_large_image',
      },
      children: [
        // Raw because Jaspr keeps only one <meta> per name.
        RawText([
          for (final scheme in ['light', 'dark'])
            '<meta name="theme-color" content="${(theme['${scheme}_colors'] as J)['background']}" media="(prefers-color-scheme: $scheme)">',
        ].join()),
        if (!notFound) ...[
          link(rel: 'canonical', href: url),
          link(rel: 'alternate', href: urlFor(spanish), attributes: {'hreflang': 'es'}),
          link(rel: 'alternate', href: urlFor(english), attributes: {'hreflang': 'en'}),
          link(rel: 'alternate', href: urlFor(spanish), attributes: {'hreflang': 'x-default'}),
        ],
        for (final e in og.entries)
          Component.element(tag: 'meta', attributes: {e.key.startsWith('twitter:') ? 'name' : 'property': e.key, 'content': '${e.value}'}),
        link(rel: 'icon', href: '/icons/favicon.svg', attributes: {'type': 'image/svg+xml'}),
        link(rel: 'icon', href: '/icons/favicon-96x96.png', attributes: {'sizes': '96x96', 'type': 'image/png'}),
        link(rel: 'apple-touch-icon', href: '/icons/apple-touch-icon.png'),
        link(rel: 'manifest', href: '/icons/site.webmanifest'),
        for (final w in ['400', '600'])
          link(rel: 'preload', href: '/fonts/latin-$w-normal.woff2', attributes: {'as': 'font', 'type': 'font/woff2', 'crossorigin': ''}),
        link(rel: 'stylesheet', href: '/styles.css?v=$_build'),
        Component.element(tag: 'style', children: [RawText(_themeCss(theme))]),
        Component.element(
          tag: 'script',
          attributes: {'type': 'application/ld+json'},
          children: [RawText(jsonEncode(ld).replaceAll('<', r'\u003c'))],
        ),
        Component.element(
          tag: 'script',
          children: [
            RawText("var r=document.documentElement,p=location.pathname;r.classList.add('js');r.dataset.nf=/^\\/en(\\/|\$)/.test(p)||/^en/i.test(navigator.language)?'en':'es';try{var t=localStorage.getItem('theme');if(t)document.documentElement.dataset.theme=t}catch(e){}"),
          ],
        ),
        Component.element(tag: 'script', attributes: {'src': '/site.js?v=$_build', 'defer': ''}),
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
      div(classes: 'sec-head reveal', [
        h2([_t(titles[key] as String)]),
      ]),
      ...children,
    ]);

    switch (key) {
      case 'hero':
        return _hero(c);
      case 'about':
        return wrap([_about(c)]);
      case 'projects':
        return wrap([
          div(classes: 'grid', [for (final p in _list(c['projects'])) _project(p, ui)]),
        ]);
      case 'skills':
        return wrap([
          div(classes: 'grid two', [
            for (final cat in _list((c['skills'] as J)['categories']))
              div(classes: 'card reveal', [
                h3(classes: 'dot', [_t(cat['title'] as String)]),
                p(classes: 'muted', [
                  for (final (i, s) in _list(cat['skills']).indexed) ...[
                    if (i > 0) _t(' • '),
                    span(attributes: {'title': '${s['level']}'}, [_t('${s['name']}')]),
                  ],
                ]),
              ]),
          ]),
        ]);
      case 'experience':
        return wrap([
          div(classes: 'timeline', [
            for (final e in _list(c['experience']))
              div(classes: 'tl-item reveal', [
                article(classes: 'card', [
                  div(classes: 'row', [
                    div([
                      h3([_t(e['position'] as String)]),
                      h4([_t(e['company'] as String)]),
                    ]),
                    span(classes: 'pill', [_t(e['duration'] as String)]),
                  ]),
                  p(classes: 'muted', [_ico('location-dot'), _t(' ${e['location']}')]),
                  p([_t(e['description'] as String)]),
                  if (e['highlights'] != null) ...[
                    h5([_t('${ui['highlights_title']}')]),
                    ul([
                      for (final h in (e['highlights'] as List)) li([_t('$h')]),
                    ]),
                  ],
                  ul(classes: 'chips', [
                    for (final t in (e['technologies'] as List)) li([_t('$t')]),
                  ]),
                ]),
              ]),
          ]),
        ]);
      case 'volunteering':
        return wrap([
          div(classes: 'grid two', [
            for (final v in _list(c['volunteering']))
              article(classes: 'card reveal', [
                div(classes: 'row', [
                  div([
                    h3([_t(v['role'] as String)]),
                    h4([_t(v['organization'] as String)]),
                  ]),
                  span(classes: 'pill', [_t(v['duration'] as String)]),
                ]),
                p([_t(v['description'] as String)]),
                if (v['impact'] != null)
                  p([
                    strong([_t('${ui['impact_label']} ')]),
                    _t(v['impact'] as String),
                  ]),
                if (v['website'] != null)
                  p([
                    _ext(
                      v['website'] as String,
                      '${ui['view_organization']}',
                      cls: 'btn ghost',
                      icon: 'arrow-up-right-from-square',
                    ),
                  ]),
              ]),
          ]),
        ]);
      case 'education':
        return wrap([
          div(classes: 'grid two', [
            for (final e in _list(c['education']))
              article(classes: 'card reveal', [
                div(classes: 'row', [
                  div([
                    h3([_ico('graduation-cap'), _t(' ${e['degree']}')]),
                    h4([_t('${e['institution']}')]),
                  ]),
                  span(classes: 'pill', [_t(e['duration'] as String)]),
                ]),
                p(classes: 'muted', [_t('${e['field']}')]),
              ]),
          ]),
        ]);
      case 'certifications':
        return wrap([
          div(classes: 'grid two', [
            for (final x in (c['certifications'] as List))
              div(classes: 'card reveal cert', [
                _ico('award'),
                span([_t('$x')]),
              ]),
          ]),
        ]);
      case 'blog':
        return _blog(c, titles[key] as String, ui);
      case 'contact':
        return _contact(c);
      default:
        return null;
    }
  }

  Component _about(J c) {
    final info = c['personal_info'] as J;
    final layout = c['layout'] as J;
    final at = layout['about_texts'] as J;
    final titles = layout['section_titles'] as J;
    Component row(String icon, String label, Component value) => div(classes: 'info-row', [
      _ico(icon),
      div([
        span(classes: 'muted small', [_t(label)]),
        div([value]),
      ]),
    ]);
    return div(classes: 'two-col', [
      div(classes: 'reveal', [
        h3([_t(at['my_story'] as String)]),
        p(classes: 'bio', [_t(info['bio'] as String)]),
        row('envelope', at['email'] as String, a(href: _mailto(info, layout['contact_texts'] as J), [_t(info['email'] as String)])),
        row('location-dot', at['location'] as String, _t(info['location'] as String)),
        row('briefcase', at['title'] as String, _t(info['title'] as String)),
      ]),
      div(classes: 'card stat reveal', [
        _ico('code'),
        div(classes: 'stat-num', [_t('${info['years_of_experience']}')]),
        p([_t('${titles['years_experience']}')]),
        p(classes: 'muted small', [_t('${titles['description_text']}')]),
      ]),
    ]);
  }

  Component _contact(J c) {
    final layout = c['layout'] as J;
    final ct = layout['contact_texts'] as J;
    final info = c['personal_info'] as J;
    return section(id: 'contact', classes: 'section', [
      div(classes: 'card contact reveal', [
        h2([_t(ct['lets_connect'] as String)]),
        h3([_t(ct['coffee_question'] as String)]),
        p([_t(ct['project_description'] as String)]),
        p([
          a(href: _mailto(info, ct), classes: 'btn', [_ico('envelope'), _t(ct['send_message'] as String)]),
        ]),
        p(classes: 'muted', [_t(ct['follow_social'] as String)]),
        _social(c),
        p(classes: 'muted small', [_t(ct['open_opportunities'] as String)]),
      ]),
    ]);
  }

  Component _blog(J c, String title, J ui) {
    final b = c['blog_config'] as J;
    final months = (ui['month_names'] as List).cast<String>();
    return section(id: 'blog', classes: 'section', [
      div(classes: 'sec-head reveal', [
        h2([_t(title)]),
        p(classes: 'muted', [_t(b['section_description'] as String)]),
      ]),
      if (posts.isEmpty) p(classes: 'muted', [_t(b['empty_message'] as String)]),
      div(classes: 'grid', [
        for (final x in posts)
          article(classes: 'card project reveal', [
            if (x.image != null) img(src: x.image!, alt: x.title, attributes: {'loading': 'lazy'}),
            h3([_ext(x.url, x.title, cls: 'plain')]),
            p(classes: 'muted small', [
              _t('${months[x.date.month - 1]} ${x.date.day}, ${x.date.year} · ${x.minutes} ${ui['min_read_text']}'),
            ]),
            p([_t(x.summary)]),
          ]),
      ]),
      p(classes: 'center', [
        _ext(
          'https://medium.com/@${(b['sources'] as List).first['username']}',
          b['view_all_text'] as String,
          cls: 'btn ghost',
          icon: 'medium',
          brand: true,
        ),
      ]),
    ]);
  }

  Component _social(J c) {
    final labels = ((c['layout'] as J)['ui_texts'] as J)['social_labels'] as J;
    const icons = {
      'x': 'x-twitter',
      'linkedin': 'linkedin',
      'github': 'github',
      'medium': 'medium',
      'instagram': 'instagram',
    };
    return ul(classes: 'socials', [
      for (final s in _list(c['social_links']))
        li([
          a(
            href: s['url'] as String,
            target: Target.blank,
            classes: 'icon-btn',
            attributes: {
              'rel': 'noopener me',
              'aria-label': '${labels[s['platform']] ?? s['platform']}',
              'title': '${labels[s['platform']] ?? s['platform']}',
            },
            [_ico(icons[s['platform']] ?? 'globe')],
          ),
        ]),
    ]);
  }

  Component _hero(J c) {
    final info = c['personal_info'] as J;
    final layout = c['layout'] as J;
    final ht = layout['hero_texts'] as J;
    return section(id: 'hero', classes: 'hero', [
      div(classes: 'hero-text', [
        p(classes: 'greeting', [_t(ht['greeting'] as String)]),
        h1([_t(info['name'] as String)]),
        p(classes: 'title', [_t(info['title'] as String)]),
        if (info['fun_fact'] != null)
          p([
            span(classes: 'pill fun', [_ico('hammer'), _t(' ${info['fun_fact']}')]),
          ]),
        p(classes: 'lead', [_t(info['subtitle'] as String)]),
        p(classes: 'muted', [_t(info['short_bio'] as String)]),
        p(classes: 'actions', [
          a(href: '#contact', classes: 'btn', [_ico('envelope'), _t(ht['contact_button'] as String)]),
          a(href: '#projects', classes: 'btn ghost', [_ico('arrow-down'), _t(ht['projects_button'] as String)]),
        ]),
        _social(c),
      ]),
      div(classes: 'hero-photo', [
        img(src: '/${info['avatar_url']}', alt: info['name'] as String, classes: 'avatar', width: 320, height: 320, attributes: {'fetchpriority': 'high'}),
      ]),
    ]);
  }

  Component _project(J pr, J ui) {
    final store = pr['store_links'] as J?;
    final image = '${pr['image_url']}';
    const storeLabel = {
      'android': ('Android', 'google-play'),
      'ios': ('iOS', 'app-store'),
      'chrome': ('Chrome', 'chrome'),
    };
    return article(classes: 'card project reveal', [
      if (pr['image_url'] != null)
        img(
          src: image.startsWith('http') ? image : '/$image',
          alt: pr['name'] as String,
          attributes: {'loading': 'lazy'},
        ),
      if (pr['featured'] == true) span(classes: 'badge', [_t('${ui['featured_badge']}')]),
      h3([_t(pr['name'] as String)]),
      p([_t(pr['description'] as String)]),
      ul(classes: 'chips', [
        for (final t in (pr['technologies'] as List)) li([_t('$t')]),
      ]),
      div(classes: 'card-links', [
        if (pr['url'] != null)
          _ext(pr['url'] as String, '${ui['view_button']}', cls: 'btn soft', icon: 'arrow-up-right-from-square'),
        if (store != null)
          for (final e in store.entries)
            if (e.value != null)
              _ext(
                e.value as String,
                storeLabel[e.key]?.$1 ?? e.key,
                cls: 'btn ghost',
                icon: storeLabel[e.key]?.$2 ?? 'link',
                brand: true,
              ),
      ]),
    ]);
  }

  Component _footer(J c) {
    final f = c['footer'] as J;
    final info = c['personal_info'] as J;
    return footer([
      p([_t(f['tagline'] as String)]),
      p(classes: 'muted', [_t(f['connect_title'] as String)]),
      _social(c),
      p(classes: 'muted small', [_t('© ${DateTime.now().year} ${info['name']}. ${f['copyright_text']}.')]),
      p(classes: 'muted small made-with', [
        _t('${f['made_with_text']} '),
        _ico('heart', 'heart'),
        _t(' ${f['with_text']} '),
        for (final (i, t) in _list(f['stack']).indexed) ...[
          if (i > 0) _t(i == _list(f['stack']).length - 1 ? ' & ' : ', '),
          _ext(t['url'] as String, t['name'] as String, cls: 'plain'),
        ],
      ]),
    ]);
  }
}
