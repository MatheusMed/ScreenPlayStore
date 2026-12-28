/// ONNX Runtime Web chamado diretamente. O plugin não funciona na compilação
/// em WebAssembly e não resolve o endereço dos assets na web.
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

@JS('ort.InferenceSession.create')
external JSPromise<_Session> _create(JSString url);

extension type _Session._(JSObject _) implements JSObject {
  external JSArray<JSString> get inputNames;
  external JSArray<JSString> get outputNames;
  external JSPromise<JSObject> run(JSObject feeds);
  external JSPromise<JSAny?> release();
}

@JS('ort.Tensor')
extension type _Tensor._(JSObject _) implements JSObject {
  external _Tensor(JSString type, JSFloat32Array data, JSArray<JSNumber> dims);
  external JSFloat32Array get data;
  external JSArray<JSNumber> get dims;
  external void dispose();
}

class InferenceModel {
  InferenceModel._(this._session);
  final _Session _session;

  static Future<InferenceModel> open(String asset) async {
    if (!globalContext.has('ort')) {
      throw StateError('ort.wasm.min.js não foi carregado.');
    }
    final url = Uri.base.resolve('assets/$asset').toString();
    return InferenceModel._(await _create(url.toJS).toDart);
  }

  Future<(Float32List, List<int>)> run(
    Float32List data,
    List<int> shape,
  ) async {
    final input = _Tensor(
      'float32'.toJS,
      data.toJS,
      [for (final d in shape) d.toJS].toJS,
    );
    final feeds = JSObject()..[_session.inputNames.toDart.first.toDart] = input;
    final outputs = await _session.run(feeds).toDart;
    final out = outputs[_session.outputNames.toDart.first.toDart]! as _Tensor;
    // Cópia: a memória da saída volta ao runtime ao ser liberada.
    final values = Float32List.fromList(out.data.toDart);
    final dims = [for (final d in out.dims.toDart) d.toDartInt];
    out.dispose();
    return (values, dims);
  }

  Future<void> close() => _session.release().toDart;
}
