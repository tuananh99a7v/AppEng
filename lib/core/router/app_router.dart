import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/practice/domain/practice.dart';
import '../../features/practice/presentation/pages/grammar_page.dart';
import '../../features/practice/presentation/pages/lookup_page.dart';
import '../../features/practice/presentation/pages/practice_hub_page.dart';
import '../../features/practice/presentation/pages/practice_session_page.dart';
import '../../features/review/domain/entities/review.dart';
import '../../features/review/presentation/pages/review_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/stats/presentation/pages/stats_page.dart';
import '../../features/words/presentation/pages/word_form_page.dart';
import '../../features/words/presentation/pages/words_page.dart';
import 'app_routes.dart';
import 'main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: _StreamListenable(authBloc.stream),
    redirect: (context, state) {
      final status = authBloc.state.status;
      final location = state.matchedLocation;
      final isOnAuthPage = location == AppRoutes.login || location == AppRoutes.register;

      return switch (status) {
        AuthStatus.unknown => location == AppRoutes.splash ? null : AppRoutes.splash,
        AuthStatus.unauthenticated => isOnAuthPage ? null : AppRoutes.login,
        AuthStatus.authenticated =>
          isOnAuthPage || location == AppRoutes.splash ? AppRoutes.home : null,
      };
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: AppRoutes.register, builder: (_, _) => const RegisterPage()),
      // Màn hình toàn trang (che bottom navigation).
      GoRoute(
        path: AppRoutes.reviewPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => ReviewPage(
          mode: ReviewMode.values.firstWhere(
            (m) => m.name == state.uri.queryParameters['mode'],
            orElse: () => ReviewMode.flashcard,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.newWord,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => WordFormPage(draft: state.extra as WordDraft?),
      ),
      GoRoute(
        path: AppRoutes.lookupPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => LookupPage(initialTerm: state.uri.queryParameters['term']),
      ),
      GoRoute(
        path: AppRoutes.grammar,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, _) => const GrammarPage(),
      ),
      GoRoute(
        path: AppRoutes.practiceSessionPath,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) => PracticeSessionPage(
          type: PracticeType.values.firstWhere(
            (t) => t.name == state.uri.queryParameters['type'],
            orElse: () => PracticeType.cloze,
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.words,
                builder: (_, _) => const WordsPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, state) => WordFormPage(wordId: state.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.practice, builder: (_, _) => const PracticeHubPage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.stats, builder: (_, _) => const StatsPage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsPage())],
          ),
        ],
      ),
    ],
  );
}

/// Chuyển Stream (của Bloc) thành Listenable để GoRouter re-evaluate redirect.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
