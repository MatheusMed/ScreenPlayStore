import 'dart:io';

import 'package:path/path.dart' as p;

import '../application/export_service.dart';
import '../domain/file_gateway.dart';

/// Grava cada arquivo e confere o tamanho em disco.
Future<void> writeFilesTo(String directory, List<ExportedFile> files) async {
  for (final f in files) {
    try {
      final file = File(p.join(directory, f.name));
      await file.writeAsBytes(f.bytes, flush: true);
      if (await file.length() != f.bytes.length) {
        throw FileSystemException('Gravação incompleta', file.path);
      }
    } on FileSystemException catch (e) {
      throw DeliveryFailed(e);
    }
  }
}
