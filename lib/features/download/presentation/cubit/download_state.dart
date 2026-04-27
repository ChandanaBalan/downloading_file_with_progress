import '../../domain/entities/download_result.dart';
import '../../domain/entities/progress_info.dart';
import '../../../../core/errors/failures.dart';

abstract class DownloadState {
  const DownloadState();
}

class DownloadInitial extends DownloadState {}

class Downloading extends DownloadState {
  final ProgressInfo progress;

  const Downloading(this.progress);
}

class Processing extends DownloadState {}

class Completed extends DownloadState {
  final DownloadResult result;

  const Completed(this.result);
}

class Cancelled extends DownloadState {}

class ErrorState extends DownloadState {
  final Failure failure;

  const ErrorState(this.failure);
}