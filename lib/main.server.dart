library;

import 'package:jaspr/server.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'blog.dart';
import 'main.server.options.dart';
import 'site_data.dart';
import 'site_page.dart';

Future<void> main() async {
  await loadPosts();
  Jaspr.initializeApp(options: defaultServerOptions);
  runApp(
    Document(
      title: 'René Sandoval',
      body: Router(
        routes: [
          for (final l in [spanish, english])
            Route(
              path: l.path,
              builder: (context, state) => SitePage(l),
              settings: RouteSettings(changeFreq: ChangeFreq.monthly, priority: l == spanish ? 1.0 : 0.8),
            ),
          Route(path: '/404', builder: (context, state) => const SitePage(spanish, notFound: true)),
        ],
      ),
    ),
  );
}
