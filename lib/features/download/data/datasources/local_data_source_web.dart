import 'dart:typed_data';

import 'local_data_source.dart';

class LocalDataSourceImpl  implements LocalDataSource {
  Uint8List? _buffer;

  @override
  Future<void> init() async {
    _buffer = Uint8List(0);
  }

  @override
  Future<void> writeChunk(List<int> chunk) async {
    final current = _buffer!;
    _buffer = Uint8List.fromList([...current, ...chunk]);
  }

  @override
  Uint8List getData() {
    return _buffer!;
  }

  @override
  Future<void> clear() async {
    _buffer = null;
  }
}