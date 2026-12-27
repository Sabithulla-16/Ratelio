import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> savePdfFile(Uint8List bytes, String filename) async {
  Directory? targetDir;
  String label = 'Downloads';

  if (Platform.isAndroid) {
    final publicDownloads = Directory('/storage/emulated/0/Download');
    if (await publicDownloads.exists()) {
      targetDir = publicDownloads;
    } else {
      targetDir = await getExternalStorageDirectory();
      label = 'App storage';
    }
  } else {
    targetDir = await getDownloadsDirectory();
  }

  targetDir ??= await getApplicationDocumentsDirectory();
  if (!await targetDir.exists()) {
    await targetDir.create(recursive: true);
  }

  var file = File(p.join(targetDir.path, filename));
  if (await file.exists()) {
    final stem = p.basenameWithoutExtension(filename);
    final ext = p.extension(filename);
    final ts = DateTime.now().millisecondsSinceEpoch;
    file = File(p.join(targetDir.path, '${stem}_$ts$ext'));
  }

  await file.writeAsBytes(bytes, flush: true);
  return '$label/${p.basename(file.path)}';
}
