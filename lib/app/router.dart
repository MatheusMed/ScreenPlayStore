import 'package:go_router/go_router.dart';

import '../features/editor/presentation/editor_screen.dart';
import '../features/export/presentation/export_screen.dart';
import '../features/projects/presentation/app_info_screen.dart';
import '../features/projects/presentation/destination_screen.dart';
import '../features/projects/presentation/home_screen.dart';
import '../features/projects/presentation/images_screen.dart';
import '../features/projects/presentation/processing_screen.dart';
import '../features/projects/presentation/review_screen.dart';
import '../features/settings/presentation/settings_screen.dart';

GoRouter createRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  // Endereço desconhecido volta ao início em vez de mostrar uma tela de erro.
  onException: (_, _, router) => router.go('/'),
  routes: [
    GoRoute(
      path: '/',
      builder: (_, _) => const HomeScreen(),
      routes: [
        GoRoute(path: 'settings', builder: (_, _) => const SettingsScreen()),
        GoRoute(path: 'new', builder: (_, _) => const AppInfoScreen()),
        GoRoute(
          path: 'p/:id/info',
          builder: (_, s) => AppInfoScreen(projectId: s.pathParameters['id']),
        ),
        GoRoute(
          path: 'p/:id/images',
          builder: (_, s) => ImagesScreen(s.pathParameters['id']!),
        ),
        GoRoute(
          path: 'p/:id/destination',
          builder: (_, s) => DestinationScreen(s.pathParameters['id']!),
        ),
        GoRoute(
          path: 'p/:id/processing',
          builder: (_, s) => ProcessingScreen(s.pathParameters['id']!),
        ),
        GoRoute(
          path: 'p/:id/review',
          builder: (_, s) => ReviewScreen(s.pathParameters['id']!),
          routes: [
            // Abre por cima da grade, que mantém a posição de rolagem.
            GoRoute(
              path: 'edit/:item',
              builder: (_, s) => EditorScreen(
                projectId: s.pathParameters['id']!,
                itemId: s.pathParameters['item']!,
              ),
            ),
            GoRoute(
              path: 'export',
              builder: (_, s) => ExportScreen(s.pathParameters['id']!),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Etapa mais adiantada em que o projeto pode ser reaberto.
String resumeLocation(String id, {required bool processed, required int count}) =>
    processed
    ? '/p/$id/review'
    : count > 0
    ? '/p/$id/images'
    : '/p/$id/info';
