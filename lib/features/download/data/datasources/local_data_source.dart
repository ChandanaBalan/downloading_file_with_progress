abstract class LocalDataSource {
  Future<void> init();
  Future<void> writeChunk(List<int> chunk);
  dynamic getData();
  Future<void> clear();
}