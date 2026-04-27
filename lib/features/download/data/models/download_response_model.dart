import '../../domain/entities/download_result.dart';

class DownloadResponseModel {
  final String filePath;
  final int size;
  final String summary;

  DownloadResponseModel({
    required this.filePath,
    required this.size,
    required this.summary,
  });

  DownloadResult toEntity() {
    return DownloadResult(
      filePath: filePath,
      size: size,
      summary: summary,
    );
  }
}