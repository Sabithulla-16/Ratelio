import 'dart:typed_data';

import 'pdf_saver_stub.dart'
    if (dart.library.io) 'pdf_saver_io.dart'
    if (dart.library.js_interop) 'pdf_saver_web.dart' as impl;

/// Saves/downloads PDF bytes directly without opening a share sheet.
/// Returns a user-friendly destination description (e.g., "Downloads/file.pdf").
Future<String> savePdfFile(Uint8List bytes, String filename) {
  return impl.savePdfFile(bytes, filename);
}
