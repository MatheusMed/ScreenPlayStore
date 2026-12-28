import '../../specs/domain/play_store_specs.dart';
import '../../specs/domain/text_policy.dart';

/// Nome seguro para arquivo: minúsculas, sem acentos e com hífens.
String slugify(String name) {
  final s = foldText(name)
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  if (s.isEmpty) return 'app';
  return s.length > 40 ? s.substring(0, 40).replaceAll(RegExp(r'-+$'), '') : s;
}

/// Exemplo: `meu-app_celular_01.png`.
String exportFileName(
  String appName,
  StoreFormat format,
  int index,
  String extension,
) =>
    '${slugify(appName)}_${format.device.slug}_'
    '${'${index + 1}'.padLeft(2, '0')}.$extension';

String exportZipName(String appName, StoreFormat format) =>
    '${slugify(appName)}_${format.device.slug}.zip';
