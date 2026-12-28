import 'shot_document.dart';

class UnsupportedDocumentVersion implements Exception {
  const UnsupportedDocumentVersion(this.version);
  final int version;

  @override
  String toString() =>
      'Documento na versão $version, mais nova que a suportada '
      '($currentDocumentVersion). Atualize o aplicativo.';
}

/// Atualiza o JSON salvo até a versão atual e cria o documento.
ShotDocument documentFromStoredJson(Map<String, dynamic> stored) {
  var json = {...stored};
  final version = (json['version'] as num?)?.toInt() ?? 1;
  if (version > currentDocumentVersion) {
    throw UnsupportedDocumentVersion(version);
  }
  if (version < 2) json = _v1ToV2(json);
  return ShotDocument.fromJson(json);
}

/// A versão 1 tinha uma única cor de fundo em `backgroundColor`.
Map<String, dynamic> _v1ToV2(Map<String, dynamic> json) {
  final color = json.remove('backgroundColor');
  json['background'] ??= {'type': 'solid', 'color': color ?? 0xffffffff};
  json['version'] = 2;
  return json;
}
