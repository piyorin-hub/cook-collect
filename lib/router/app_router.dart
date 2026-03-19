import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/extraction/presentation/screens/extraction_screen.dart';
import '../features/recipe_detail/presentation/screens/recipe_detail_screen.dart';
import '../features/recipe_list/presentation/screens/recipe_list_screen.dart';
import '../shared/widgets/app_scaffold.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => AppScaffold(child: child),
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ExtractionScreen(),
          ),
        ),
        GoRoute(
          path: '/recipes',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: RecipeListScreen(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/recipe/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => RecipeDetailScreen(
        recipeId: state.pathParameters['id']!,
      ),
    ),
  ],
);
