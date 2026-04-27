abstract class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

class DownloadCancelledFailure extends Failure {
  const DownloadCancelledFailure() : super("Download cancelled");
}

class InvalidUrlFailure extends Failure {
  const InvalidUrlFailure() : super("Invalid URL");
}

class FileWriteFailure extends Failure {
  const FileWriteFailure(String message) : super(message);
}

class ProcessingFailure extends Failure {
  const ProcessingFailure(String message) : super(message);
}

class CorruptedFileFailure extends Failure {
  const CorruptedFileFailure() : super("Corrupted file");
}

class UnknownFailure extends Failure {
  const UnknownFailure(String message) : super(message);
}