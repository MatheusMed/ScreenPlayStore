/// O mesmo Rust em WebAssembly, dentro de um Web Worker. Não usa memória
/// compartilhada, então funciona sem os cabeçalhos COOP/COEP.
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

typedef RustRunner =
    Future<Uint8List?> Function(int op, List<double> params, Uint8List data);

extension type _Request._(JSObject _) implements JSObject {
  external factory _Request({
    int id,
    int op,
    JSFloat64Array params,
    JSUint8Array data,
  });
}

extension type _Reply._(JSObject _) implements JSObject {
  external int get id;
  external JSUint8Array? get out;
}

/// Nulo quando o navegador não abre o worker ou o módulo.
Future<RustRunner?> openRust() async {
  final web.Worker worker;
  try {
    worker = web.Worker('vitrine_core/worker.js'.toJS);
  } on Object {
    return null;
  }
  final pending = <int, Completer<Uint8List?>>{};
  final ready = Completer<bool>();
  var next = 0;
  worker
    ..onerror = (web.Event _) {
      if (!ready.isCompleted) ready.complete(false);
      for (final c in pending.values) {
        c.complete(null);
      }
      pending.clear();
    }.toJS
    ..onmessage = (web.MessageEvent e) {
      final reply = e.data! as _Reply;
      if (reply.id < 0) {
        if (!ready.isCompleted) ready.complete(reply.id == -1);
      } else {
        pending.remove(reply.id)?.complete(reply.out?.toDart);
      }
    }.toJS;
  final ok = await ready.future.timeout(
    const Duration(seconds: 10),
    onTimeout: () => false,
  );
  if (!ok) {
    worker.terminate();
    return null;
  }
  return (int op, List<double> params, Uint8List data) {
    final id = next++, c = pending[id] = Completer<Uint8List?>();
    worker.postMessage(
      _Request(
        id: id,
        op: op,
        params: Float64List.fromList(params).toJS,
        data: data.toJS,
      ),
    );
    return c.future;
  };
}
