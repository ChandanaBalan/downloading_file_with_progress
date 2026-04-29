import 'dart:io';
import 'package:path_provider/path_provider.dart';

import 'local_data_source.dart';

class LocalDataSourceImpl  implements LocalDataSource {
  File? _file;

  @override
  Future<void> init() async {
    final dir = await getTemporaryDirectory();
    _file = File(
      '${dir.path}/download_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Future<void> writeChunk(List<int> chunk) async {
    await _file!.writeAsBytes(chunk, mode: FileMode.append);
  }

  @override
  String getData() {
    return _file!.path;
  }

  @override
  Future<void> clear() async {
    if (_file != null && await _file!.exists()) {
      await _file!.delete();
    }
  }
}