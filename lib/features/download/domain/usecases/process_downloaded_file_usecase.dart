import '../repositories/download_repository.dart';
import '../entities/download_result.dart';

class ProcessDownloadedFileUseCase {
  final DownloadRepository repository;

  ProcessDownloadedFileUseCase(this.repository);

  Future<DownloadResult> call(String filePath) {
    return repository.processFile(filePath);
  }
}