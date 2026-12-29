# Personal Website 🚀

A modern, fully configurable and multilingual personal website, pre-rendered with [Jaspr](https://jaspr.site) (Dart) to showcase experience, projects, education, certifications, and blog articles professionally, with real HTML for search engines.

![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Jaspr](https://img.shields.io/badge/Jaspr-static-4285F4?style=for-the-badge)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)

Live site: https://renes.dev

## ✨ Features

- 🎨 **Fully configurable** via JSON files in `content/`
- 🌍 **One URL per language**: `/` (Spanish) and `/en` (English), with `hreflang`, canonical URLs and `sitemap.xml`
- 🔎 **SEO first**: pre-rendered HTML, Open Graph / Twitter tags, JSON-LD `Person` data
- 🌗 **Light / dark / auto theme** (colors come from the JSON, choice is remembered)
- 📝 **Blog**: latest Medium posts fetched at build time (no client requests)
- ⚡ **Fast**: static pages, almost no JavaScript (theme toggle and nav highlight only)
- 📱 **Responsive**, mobile first, accessible focus styles and reduced-motion support

## 🚀 Quick Start

```bash
make setup     # installs the Jaspr CLI and dependencies
make dev       # dev server with hot reload
make build     # static build into build/jaspr (pages + sitemap.xml)
make deploy    # clean + build + firebase deploy --only hosting
```

Requirements: Dart SDK 3.10+ and the Firebase CLI (for deploys).

## ⚙️ Configuration

| File | Purpose |
|------|---------|
| `content/website_config_default.json` | Spanish content, layout, labels and theme colors |
| `content/website_config_english.json` | English content |
| `content/seo_config.json` | Base URL, analytics id and SEO defaults |

Section order and visibility come from `layout.section_order` and `layout.show_*_section`. Project images live in `web/images/projects/` and are referenced from the JSON.

## 🛠️ Project Structure

```
content/            JSON content (single source of truth)
lib/main.server.dart  Routes (/ and /en) and build-time blog fetch
lib/site_page.dart    Page, SEO head and sections
lib/blog.dart         Medium RSS reader (build time)
web/                  Static files: styles.css, site.js, images, icons, privacy pages
firebase.json         Hosting config (public: build/jaspr)
```

## 🚀 Deployment

Firebase Hosting serves `build/jaspr`. Run `make build` and then `make deploy-only`.

## 📄 License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

## 🙏 Credits

Poppins (`web/fonts/`) is self-hosted under the [SIL Open Font License](https://openfontlicense.org).

UI and brand icons in `web/icons/ui/` are from [Font Awesome Free](https://fontawesome.com) (icons: CC BY 4.0).
