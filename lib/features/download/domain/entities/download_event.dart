import 'progress_info.dart';
import 'download_result.dart';

abstract class DownloadEvent {
  const DownloadEvent();
}

class DownloadProgressEvent extends DownloadEvent {
  final ProgressInfo progress;

  const DownloadProgressEvent(this.progress);
}

class DownloadProcessingEvent extends DownloadEvent {
  const DownloadProcessingEvent();
}

class DownloadCompletedEvent extends DownloadEvent {
  final DownloadResult result;

  const DownloadCompletedEvent(this.result);
}