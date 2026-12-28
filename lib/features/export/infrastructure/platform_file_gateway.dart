import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

import '../../imaging/application/image_import.dart';
import '../application/export_service.dart';
import '../domain/file_gateway.dart';
import 'write_files.dart';

class PlatformFileGateway implements FileGateway {
  const PlatformFileGateway();

  @override
  Future<List<IncomingFile>> pickImages({bool multiple = true}) async {
    const extensions = ['png', 'jpg', 'jpeg', 'webp'];
    final files = multiple
        ? await FilePicker.pickFiles(
            type: FileType.custom,
            allowedExtensions: extensions,
          )
        : [
            ?await FilePicker.pickFile(
              type: FileType.custom,
              allowedExtensions: extensions,
            ),
          ];
    return [for (final f in files) IncomingFile(f.name, f.readAsBytes)];
  }

  @override
  List<DeliveryKind> get deliveries => kIsWeb
      ? const [DeliveryKind.zip, DeliveryKind.each]
      : switch (defaultTargetPlatform) {
          TargetPlatform.android || TargetPlatform.iOS => const [
            DeliveryKind.gallery,
            DeliveryKind.share,
          ],
          _ => const [DeliveryKind.folder, DeliveryKind.zip],
        };

  @override
  Future<bool> deliver(
    DeliveryKind kind,
    List<ExportedFile> files,
    String zipName,
  ) async {
    try {
      switch (kind) {
        case DeliveryKind.folder:
          final dir = await FilePicker.pickDirectory();
          if (dir == null) return false;
          await writeFilesTo(dir.toFilePath(), files);
          return true;
        case DeliveryKind.zip:
          final uri = await FilePicker.saveFile(
            fileName: zipName,
            bytes: await compute(buildZip, files),
            mimeType: 'application/zip',
          );
          // Na web o download começa sem devolver um caminho.
          return kIsWeb || uri != null;
        case DeliveryKind.each:
          for (final f in files) {
            await FilePicker.saveFile(
              fileName: f.name,
              bytes: f.bytes,
              mimeType: _mime(f.name),
            );
          }
          return true;
        case DeliveryKind.gallery:
          if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
            throw const DeliveryFailed('Sem permissão para salvar na galeria.');
          }
          for (final f in files) {
            await Gal.putImageBytes(
              f.bytes,
              name: f.name.replaceAll(RegExp(r'\.\w+$'), ''),
            );
          }
          return true;
        case DeliveryKind.share:
          final result = await SharePlus.instance.share(
            ShareParams(
              files: [
                for (final f in files)
                  XFile.fromData(f.bytes, name: f.name, mimeType: _mime(f.name)),
              ],
              fileNameOverrides: [for (final f in files) f.name],
            ),
          );
          return result.status != ShareResultStatus.dismissed;
      }
    } on DeliveryFailed {
      rethrow;
    } on Object catch (e) {
      throw DeliveryFailed(e);
    }
  }

  static String _mime(String name) =>
      name.endsWith('.png') ? 'image/png' : 'image/jpeg';
}
