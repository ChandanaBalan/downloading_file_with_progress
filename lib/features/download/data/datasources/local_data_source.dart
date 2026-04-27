import 'dart:io';
import 'package:path_provider/path_provider.dart';

class LocalDataSource {
  Future<File> createFile() async {
    final dir = await getTemporaryDirectory(); 
    final file = File(
      '${dir.path}/download_${DateTime.now().millisecondsSinceEpoch}',
    );
    return file;
  }

  Future<void> writeChunk(File file, List<int> chunk) async {
    await file.writeAsBytes(chunk, mode: FileMode.append);
  }

  Future<void> deleteFile(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }
}