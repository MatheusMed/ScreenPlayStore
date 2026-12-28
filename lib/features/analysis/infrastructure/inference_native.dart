import 'dart:typed_data';

import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';

/// Modelo ONNX com uma entrada e uma saída, ambas em ponto flutuante.
class InferenceModel {
  InferenceModel._(this._session);
  final OrtSession _session;

  static Future<InferenceModel> open(String asset) async =>
      InferenceModel._(await OnnxRuntime().createSessionFromAsset(asset));

  /// Devolve os valores e o formato da saída.
  Future<(Float32List, List<int>)> run(
    Float32List data,
    List<int> shape,
  ) async {
    final input = await OrtValue.fromList(data, shape);
    Map<String, OrtValue>? outputs;
    try {
      outputs = await _session.run({_session.inputNames.first: input});
      final first = outputs[_session.outputNames.first]!;
      final raw = await first.asFlattenedList();
      final values = raw is Float32List
          ? raw
          : Float32List.fromList([for (final v in raw) (v as num).toDouble()]);
      return (values, first.shape);
    } finally {
      await input.dispose();
      for (final o in outputs?.values ?? const <OrtValue>[]) {
        await o.dispose();
      }
    }
  }

  Future<void> close() => _session.close();
}
