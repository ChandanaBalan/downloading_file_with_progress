import 'package:downloading_file_with_progress/features/download/domain/entities/download_event.dart';
import 'package:downloading_file_with_progress/features/download/domain/repositories/download_repository.dart';


class DownloadLargeFileUseCase {
  final DownloadRepository repository;

  DownloadLargeFileUseCase(this.repository);

  Stream<DownloadEvent> call(String url) {
    return repository.downloadFile(url);
  }
}