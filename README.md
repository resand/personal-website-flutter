# Personal Website 🚀

A modern, fully configurable and multilingual personal website, pre-rendered with [Jaspr](https://jaspr.site) (Dart) to showcase experience, projects, education, certifications, and blog articles professionally, with real HTML for search engines.

![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Jaspr](https://img.shields.io/badge/Jaspr-static-4285F4?style=for-the-badge)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)

Live site: https://renes.dev

## ✨ Features

- 🎨 **Configured from JSON**: texts, colors, links and section order live in `content/`, no code changes needed
- 🌍 **One URL per language**: `/` (Spanish) and `/en` (English), with `hreflang`, canonical URLs and `sitemap.xml`
- 🔎 **SEO first**: pre-rendered HTML, Open Graph / Twitter tags, social card, JSON-LD `ProfilePage` + `Person`
- 🤖 **AI friendly**: `llms.txt` generated from the same content on every build
- 🌗 **Light / dark / auto theme**, remembered per visitor
- 📝 **Blog**: latest Medium posts fetched at build time (no client requests)
- 📱 **Responsive**: top navigation on desktop, bottom tab bar with a "More" sheet on phones and tablets
- ⚡ **Fast and private**: about 3 KB of JavaScript, self-hosted font, no analytics
- 🔒 **Hardened**: Content-Security-Policy and other security headers, real 404 page

## 🚀 Quick Start

Requirements: Dart SDK 3.10+ and the Firebase CLI (only to deploy).

```bash
make setup     # installs the Jaspr CLI and dependencies
make dev       # dev server with hot reload at http://localhost:8080
```

| Command | What it does |
|---------|--------------|
| `make dev` | Dev server. **Restart it after editing `content/*.json`**: they are read once at startup |
| `make check` | Static analysis + content validation (see below) |
| `make build` | Minified static site in `build/jaspr`: pages, `404.html`, `sitemap.xml`, `llms.txt` |
| `make deploy-only` | Uploads the existing build to Firebase Hosting |
| `make deploy` | clean + check + build + deploy |

To preview the build with the real hosting rules (headers, clean URLs, 404): `make build && firebase serve --only hosting`.

## ⚙️ Configuration

| File | What goes there |
|------|-----------------|
| `content/site.json` | Everything shared by all languages: theme, links, section order, blog source |
| `content/es.json` | Spanish texts |
| `content/en.json` | English texts |

Each page uses `site.json` with its language file merged on top. If a key exists in both, the language file wins, so any shared value can be overridden for one language.

### `site.json`

| Key | Purpose |
|-----|---------|
| `base_url` | Public URL, used for canonical links, sitemap and social tags |
| `social_image_url` | 1200x630 image shown when the site is shared |
| `personal_info` | Name, email, years of experience, avatar and logos |
| `social_links` | `platform` + `url`. Labels are in `ui_texts.social_labels` and icons in `_social()` (`lib/site_page.dart`); unknown platforms get a globe |
| `certifications` | List of certification names |
| `theme.font_family` | Font name. The files are in `web/fonts/` and declared in `web/styles.css` |
| `theme.light_colors`, `theme.dark_colors` | Each color becomes a CSS variable: `on_surface` is `var(--on-surface)` |
| `layout.section_order` | Which sections are shown and in what order. **Remove one from the list to hide it** |
| `blog_config` | Medium RSS `sources` (with `enabled`) and `max_posts_to_show` |
| `footer.stack` | "Made with" links |

The first four sections of `section_order` are the tabs of the mobile bar; the rest go under "More".

### `es.json` / `en.json`

| Key | Purpose |
|-----|---------|
| `personal_info` | Title, subtitle, bio, short bio, fun fact, location |
| `experience`, `education`, `volunteering` | Timeline and cards, newest first |
| `skills.categories` | Groups of skills; `level` is shown as a tooltip |
| `projects` | Project cards (see the example) |
| `layout.navigation_labels`, `layout.section_titles` | Menu labels and section headings |
| `layout.hero_texts`, `about_texts`, `contact_texts`, `ui_texts` | Every other label, including the prefilled email subject and body |
| `meta` | Page title, description, keywords and social image alt text |
| `footer`, `blog_config` | Footer and blog labels |

### Common tasks

**Add a project.** Put the image in `web/images/projects/` (WebP, about 1000 px wide, shown at 16:9) and add the same entry to both language files, translating `name` and `description`:

```json
{
  "name": "My app",
  "description": "What it does, in one or two sentences.",
  "technologies": ["Flutter", "Firebase"],
  "url": "https://example.com",
  "store_links": { "android": "https://…", "ios": "https://…", "chrome": "https://…" },
  "image_url": "images/projects/my-app.webp",
  "featured": true
}
```

`store_links` and `featured` are optional. With `store_links`, the card shows one button per store.

**Change the colors.** Edit `theme` in `site.json`. Keep a contrast of at least 4.5:1 between text and background; `on_accent` is the text color on accent buttons.

**Publish a new blog post.** Posts are read when building, so run `make deploy` after publishing on Medium.

**Add an icon.** Save the SVG in `web/icons/ui/NAME.svg`; it takes the color of the surrounding text.

**Add a language.** Create `content/xx.json`, declare it next to `spanish` and `english` in `lib/site_data.dart`, and add it to the routes in `lib/main.server.dart`. The `hreflang` tags and the language switch in `lib/site_page.dart` list the two current languages and need the new one too.

### Validation

`make check` fails when the language files drift apart: missing keys, lists of different length, links that do not match, or images that do not exist.

## 🛠️ Project Structure

```
content/              Site configuration and texts (single source of truth)
lib/main.server.dart  Routes: /, /en and the 404 page
lib/site_data.dart    Languages and config loading (shared + language merge)
lib/site_page.dart    SEO head, sections and 404 page
lib/blog.dart         Medium RSS reader (build time)
tool/                 Content validation and post-build step (404, sitemap, minify, llms.txt)
web/                  Static files: styles, script, fonts, icons, images, privacy pages
firebase.json         Hosting: security headers, caching, clean URLs
```

## 🚀 Deployment

Firebase Hosting serves `build/jaspr`, with Cloudflare in front of the domain.

- **Caching**: static assets are cached for 7 days. CSS and JS URLs carry a per-build version, so a release is visible right away. Rename an image when you replace it.
- **Content-Security-Policy**: a new third-party script, font or API has to be allowed in `firebase.json` or the browser will block it.
- **AI crawlers**: allowed in Cloudflare under Security > Settings > "AI Crawler and Agent access policies". That setting overrides `web/robots.txt`.

Releases follow git flow: `feature/*` → `develop` → `release/x.y.z` → `main` + tag `vX.Y.Z`. Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## 📄 License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

## 🙏 Credits

Poppins (`web/fonts/`) is self-hosted under the [SIL Open Font License](https://openfontlicense.org).

UI and brand icons in `web/icons/ui/` are from [Font Awesome Free](https://fontawesome.com) (icons: CC BY 4.0).
