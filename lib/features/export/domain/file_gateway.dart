import '../../imaging/application/image_import.dart';
import '../application/export_service.dart';

/// Formas de entregar os arquivos, conforme a plataforma.
enum DeliveryKind { folder, zip, each, gallery, share }

/// O sistema recusou a gravação (sem permissão, disco cheio etc.).
class DeliveryFailed implements Exception {
  const DeliveryFailed(this.cause);
  final Object cause;

  @override
  String toString() => 'DeliveryFailed: $cause';
}

/// Acesso a arquivos do sistema: seleção de imagens e entrega do resultado.
abstract interface class FileGateway {
  Future<List<IncomingFile>> pickImages({bool multiple = true});

  List<DeliveryKind> get deliveries;

  /// Devolve falso quando o usuário desiste.
  Future<bool> deliver(
    DeliveryKind kind,
    List<ExportedFile> files,
    String zipName,
  );
}
