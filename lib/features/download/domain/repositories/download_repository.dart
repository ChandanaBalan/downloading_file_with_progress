import 'package:downloading_file_with_progress/features/download/domain/entities/download_event.dart';
import 'package:downloading_file_with_progress/features/download/domain/entities/download_result.dart';



abstract class DownloadRepository {
  //  Stream<ProgressInfo> downloadFile(String url);

  Future<DownloadResult> processFile(String filePath);

   Stream<DownloadEvent> downloadFile(String url);


  Future<void> cancelDownload();
}