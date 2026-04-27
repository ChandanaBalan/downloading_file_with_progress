import 'failures.dart';

class ExceptionMapper {
  static Failure map(dynamic e) {
    if (e.toString().contains("Socket")) {
      return NetworkFailure(e.toString());
    } else if (e.toString().contains("cancel")) {
      return const DownloadCancelledFailure();
    } else if (e.toString().contains("Invalid URL")) {
      return const InvalidUrlFailure();
    } else if (e.toString().contains("File write")) {
      return FileWriteFailure(e.toString());
    } else if (e.toString().contains("Processing")) {
      return ProcessingFailure(e.toString());
    } else if (e.toString().contains("Corrupted")) {
      return const CorruptedFileFailure();
    } else {
      return UnknownFailure(e.toString());
    }
  }
}