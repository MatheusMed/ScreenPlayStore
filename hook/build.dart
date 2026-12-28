import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_rust/native_toolchain_rust.dart';

/// Compila o núcleo em Rust junto com o app. Sem Rust na máquina, o build
/// continua e o app usa a implementação em Dart.
void main(List<String> args) => build(args, (input, output) async {
  if (!input.config.buildCodeAssets) return;
  if (!await _hasCargo()) {
    stderr.writeln('Rust não encontrado: o app usará o núcleo em Dart.');
    return;
  }
  await const RustBuilder(
    assetName: 'features/imaging/infrastructure/rust_bridge_native.dart',
  ).run(input: input, output: output);
});

Future<bool> _hasCargo() async {
  try {
    return (await Process.run('cargo', ['--version'])).exitCode == 0;
  } on ProcessException {
    return false;
  }
}
