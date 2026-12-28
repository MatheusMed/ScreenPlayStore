import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (package, file) in const [
      ('Poppins', 'OFL-poppins'),
      ('Barlow', 'OFL-barlow'),
      ('Kanit', 'OFL-kanit'),
      ('Lato', 'OFL-lato'),
      ('DM Serif Display', 'OFL-dmserifdisplay'),
      ('PP-OCRv5 (PaddleOCR)', 'PaddleOCR-LICENSE'),
      ('Rust: flate2, zlib-rs, jpeg-encoder', 'rust-crates'),
      ('ONNX Runtime Web', 'onnxruntime-web-LICENSE'),
    ]) {
      final text = await rootBundle.loadString('assets/licenses/$file.txt');
      yield LicenseEntryWithLineBreaks([package], text);
    }
  });
  runApp(const ProviderScope(child: ScreenPlayStoreApp()));
}
