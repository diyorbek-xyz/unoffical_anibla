import 'package:application/core/config/theme/app_colors.dart';
import 'package:application/features/polished/pages/media_page.dart';
import 'package:application/features/polished/wrappers/profile_wrapper.dart';
import 'package:application/features/polished/pages/watch_page.dart';
import 'package:application/features/auth/presentation/pages/login_page.dart';
import 'package:application/features/polished/pages/main_layout.dart';
import 'package:application/features/mano/presentation/pages/manga_page.dart';
import 'package:application/features/mano/presentation/pages/novel_page.dart';
import 'package:application/features/mano/presentation/pages/read_page.dart';
import 'package:application/features/polished/pages/home_page.dart';
import 'package:application/features/polished/pages/medias_page.dart';
import 'package:application/features/polished/pages/search_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter routerConfig(String initial) => GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: initial,
  routes: <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => MainPage(shell: navigationShell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorKey,
          routes: [GoRoute(path: '/', name: "home", builder: (context, state) => PolishedHomePage())],
        ),
        StatefulShellBranch(
          initialLocation: "/mangas",
          routes: [
            GoRoute(path: "/mangas", name: "mangas", builder: (context, state) => MangaPage()),
            GoRoute(path: "/novels", name: "novels", builder: (context, state) => NovelPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/explore', name: "explore", builder: (context, state) => const SearchPage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/saved',
              name: "saved",
              builder: (context, state) => Container(color: context.colors.error),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: "/profile/anibla",
              name: "anibla",
              pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const ProfileWrapper(false)),
            ),
            GoRoute(
              path: "/profile/mano",
              name: "mano",
              pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const ProfileWrapper(true)),
            ),
          ],
        ),
      ],
    ),
    GoRoute(name: "media", path: "/media", builder: (context, state) => MediaPage(.fromJson(state.uri.queryParameters))),
    GoRoute(
      name: "watch",
      path: "/watch",
      builder: (context, state) => WatchPage(.new(type: .comics, mediaKey: "")),
    ),
    GoRoute(name: "read", path: "/read", builder: (context, state) => ReadPage(.fromJson(state.uri.queryParameters))),
    GoRoute(name: "media-list", path: "/media-list", builder: (context, state) => MediasPage.fromRoute(state)),
    GoRoute(name: "login", path: "/login", builder: (context, state) => const LoginPage()),
    GoRoute(name: "p-home", path: "/p-home", builder: (context, state) => const PolishedHomePage()),
  ],
);
