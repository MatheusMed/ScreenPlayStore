import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/analysis/application/screen_analyzer.dart';
import '../features/analysis/domain/ocr_engine.dart';
import '../features/analysis/infrastructure/pp_ocr_engine.dart';
import '../features/composer/domain/copywriter_provider.dart';
import '../features/composer/infrastructure/cloud_copywriter.dart';
import '../features/document/domain/text_measurer.dart';
import '../features/export/application/export_controller.dart';
import '../features/export/application/export_service.dart';
import '../features/export/domain/file_gateway.dart';
import '../features/export/infrastructure/platform_file_gateway.dart';
import '../features/imaging/domain/image_core.dart';
import '../features/imaging/infrastructure/rust_image_core.dart';
import '../features/projects/application/project_controller.dart';
import '../features/projects/domain/project_repository.dart';
import '../features/projects/infrastructure/app_database.dart';
import '../features/render/preview_images.dart';
import '../features/render/text_layout.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/domain/settings_store.dart';
import '../features/settings/infrastructure/secure_secret_store.dart';

/// Rust quando o módulo carrega; Dart em qualquer outro caso.
final imageCoreProvider = Provider<ImageCore>((_) => RustImageCore());

final databaseProvider = Provider((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final projectRepositoryProvider = Provider<ProjectRepository>(
  (ref) => DriftProjectRepository(ref.watch(databaseProvider)),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => DriftSettingsStore(ref.watch(databaseProvider)),
);

/// Nulo na web: a chave da IA fica só no backend.
final secretStoreProvider = Provider<SecretStore?>(
  (_) => kIsWeb ? null : const SecureSecretStore(),
);

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

final ocrEngineProvider = Provider<OcrEngine?>((ref) {
  final engine = PpOcrEngine(ref.watch(imageCoreProvider));
  ref.onDispose(engine.dispose);
  return engine;
});

final screenAnalyzerProvider = Provider(
  (ref) => ScreenAnalyzer(
    core: ref.watch(imageCoreProvider),
    ocr: ref.watch(ocrEngineProvider),
    // O cartão já é sinalizado; o motivo fica no log.
    onOcrError: (e) => debugPrint('$e'),
  ),
);

final textMeasurerProvider = Provider<TextMeasurer>(
  (_) => const FlutterTextMeasurer(),
);

final fileGatewayProvider = Provider<FileGateway>(
  (_) => const PlatformFileGateway(),
);

/// Frases por IA em nuvem. Nulo enquanto o usuário não ativar.
final copywriterProvider = Provider<CopywriterProvider?>((ref) {
  final s = ref.watch(settingsProvider);
  if (!s.cloudEnabled) return null;
  final CloudCopywriter writer;
  if (kIsWeb) {
    final uri = Uri.tryParse(s.backendUrl);
    if (uri == null || s.backendUrl.isEmpty) return null;
    writer = CloudCopywriter.viaBackend(Uri.base.resolveUri(uri));
  } else {
    final key = s.apiKey;
    if (key == null) return null;
    writer = CloudCopywriter.direct(key);
  }
  ref.onDispose(writer.close);
  return writer;
});

final previewImagesProvider = Provider((ref) {
  final images = PreviewImages(ref.watch(projectRepositoryProvider).asset);
  ref.onDispose(images.dispose);
  return images;
});

final exportServiceProvider = Provider(
  (ref) => ExportService(
    core: ref.watch(imageCoreProvider),
    readAsset: ref.watch(projectRepositoryProvider).asset,
  ),
);

final projectListProvider = StreamProvider(
  (ref) => ref.watch(projectRepositoryProvider).watchAll(),
);

final projectProvider =
    NotifierProvider.family<ProjectController, ProjectState, String>(
      ProjectController.new,
      isAutoDispose: true,
    );

final exportProvider =
    NotifierProvider.family<ExportController, ExportState, String>(
      ExportController.new,
      isAutoDispose: true,
    );
