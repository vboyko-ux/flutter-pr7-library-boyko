import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/book_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_books_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reserve_screen.dart';
import 'screens/return_date_screen.dart';
import 'screens/scaffold_with_nav.dart';
import 'state/library_state.dart';

/// Ключ кореневого навігатора: екрани поверх нижньої панелі.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Карта маршрутів (див. README):
///
/// | Шлях                            | Екран             | Захист        |
/// |---------------------------------|-------------------|---------------|
/// | /catalog?genre=...              | CatalogScreen     | —             |
/// | /catalog/book/:bookId           | BookScreen        | —             |
/// | /catalog/book/:bookId/reserve   | ReserveScreen     | потрібен вхід |
/// | /my-books                       | MyBooksScreen     | —             |
/// | /profile                        | ProfileScreen     | —             |
/// | /login?from=...                 | LoginScreen       | —             |
/// | /return-date?current=yyyy-mm-dd | ReturnDateScreen  | —             |
GoRouter buildRouter(LibraryState state, {String initialLocation = '/catalog'}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: state, // вхід/вихід → redirect перераховується
    errorBuilder: (context, s) => NotFoundScreen(location: s.uri.toString()),
    redirect: (context, s) {
      final isReserve = s.matchedLocation.endsWith('/reserve');
      if (isReserve && !state.loggedIn) {
        // запам'ятовуємо адресу, куди йшов користувач
        return Uri(path: '/login', queryParameters: {'from': s.uri.toString()})
            .toString();
      }
      if (s.matchedLocation == '/login' && state.loggedIn) {
        return s.uri.queryParameters['from'] ?? '/catalog'; // повернення назад
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, s) => LoginScreen(from: s.uri.queryParameters['from']),
      ),
      GoRoute(
        path: '/return-date',
        builder: (context, s) => ReturnDateScreen(
          initial: DateTime.tryParse(s.uri.queryParameters['current'] ?? ''),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, s, shell) => ScaffoldWithNav(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/catalog',
              builder: (context, s) =>
                  CatalogScreen(genreSlug: s.uri.queryParameters['genre']),
              routes: [
                GoRoute(
                  path: 'book/:bookId',
                  builder: (context, s) =>
                      BookScreen(bookId: s.pathParameters['bookId']!),
                  routes: [
                    GoRoute(
                      path: 'reserve',
                      parentNavigatorKey: rootNavigatorKey, // поверх нижньої панелі
                      builder: (context, s) =>
                          ReserveScreen(bookId: s.pathParameters['bookId']!),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/my-books', builder: (context, s) => const MyBooksScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (context, s) => const ProfileScreen()),
          ]),
        ],
      ),
    ],
  );
}
