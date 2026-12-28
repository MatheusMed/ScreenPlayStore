/// Funções exportadas por `rust/src/lib.rs`, compiladas pelo `hook/build.dart`.
library;

import 'dart:ffi';
import 'dart:isolate';
import 'dart:typed_data';

@Native<Pointer<Uint8> Function(Size)>(symbol: 'image_core_alloc')
external Pointer<Uint8> _alloc(int len);

@Native<Void Function(Pointer<Uint8>, Size)>(symbol: 'image_core_free')
external void _free(Pointer<Uint8> ptr, int len);

@Native<
  Pointer<Uint8> Function(
    Uint32,
    Pointer<Uint8>,
    Size,
    Pointer<Uint8>,
    Size,
    Pointer<Uint8>,
  )
>(symbol: 'image_core_run')
external Pointer<Uint8> _run(
  int op,
  Pointer<Uint8> params,
  int paramsLen,
  Pointer<Uint8> data,
  int dataLen,
  Pointer<Uint8> outLen,
);

/// Executa uma operação; nulo quando o Rust recusa os argumentos.
typedef RustRunner =
    Future<Uint8List?> Function(int op, List<double> params, Uint8List data);

/// Nulo quando a biblioteca não foi compilada ou não carrega.
Future<RustRunner?> openRust() async {
  try {
    _free(_alloc(8), 8);
  } on Object {
    return null;
  }
  return (int op, List<double> params, Uint8List data) =>
      Isolate.run(() => _call(op, params, data));
}

Uint8List? _call(int op, List<double> params, Uint8List data) {
  final numbers = Float64List.fromList(params).buffer.asUint8List();
  final p = _alloc(numbers.length), d = _alloc(data.length), n = _alloc(8);
  try {
    p.asTypedList(numbers.length).setAll(0, numbers);
    d.asTypedList(data.length).setAll(0, data);
    final out = _run(op, p, params.length, d, data.length, n);
    if (out == nullptr) return null;
    final size = n.asTypedList(8);
    var length = 0;
    for (var i = sizeOf<Size>() - 1; i >= 0; i--) {
      length = length << 8 | size[i];
    }
    try {
      return Uint8List.fromList(out.asTypedList(length));
    } finally {
      _free(out, length);
    }
  } finally {
    _free(p, numbers.length);
    _free(d, data.length);
    _free(n, 8);
  }
}
