import 'dart:async';
import 'dart:io';
import 'package:downloading_file_with_progress/core/errors/exception_mapper.dart';
import 'package:downloading_file_with_progress/core/utils/isolate_helper.dart';
import 'package:downloading_file_with_progress/core/utils/validators.dart';
import 'package:downloading_file_with_progress/features/download/data/datasources/local_data_source.dart';
import 'package:downloading_file_with_progress/features/download/data/datasources/remote_data_source.dart';
import 'package:downloading_file_with_progress/features/download/data/isolate/file_processing_worker.dart';
import 'package:downloading_file_with_progress/features/download/data/models/download_response_model.dart';
import 'package:downloading_file_with_progress/features/download/domain/entities/download_event.dart';
import 'package:downloading_file_with_progress/features/download/domain/entities/download_result.dart';
import 'package:downloading_file_with_progress/features/download/domain/entities/progress_info.dart';
import 'package:downloading_file_with_progress/features/download/domain/repositories/download_repository.dart';



class DownloadRepositoryImpl implements DownloadRepository {
  final RemoteDataSource remote;
  final LocalDataSource local;

  DownloadRepositoryImpl({
    required this.remote,
    required this.local,
  });

  int _operationId = 0;
  int _activeOperationId = 0;

  bool _isCancelled = false;

  @override
  Stream<DownloadEvent> downloadFile(String url) async* {
    final currentId = ++_operationId;
    _activeOperationId = currentId;
    _isCancelled = false;

    if (!Validators.isValidUrl(url)) {
      throw Exception("Invalid URL");
    }

    File? file;

    try {
      final total = await remote.getContentLength(url);
      file = await local.createFile();

      int received = 0;

      await for (final chunk in remote.downloadStream(url)) {
        if (_isCancelled || currentId != _activeOperationId) return;

        received += chunk.length;

        await local.writeChunk(file, chunk);

        yield DownloadProgressEvent(
        ProgressInfo(received: received, total: total),
        );
      }

      if (_isCancelled) {
        await local.deleteFile(file);
        throw Exception("cancel");
      }

      // PROCESSING

      yield  const DownloadProcessingEvent(); 

      final result = await IsolateHelper.run(
        fileProcessingWorker,
        file.path,
      );

      if (result["error"] != null) {
        throw Exception(result["error"]);
      }

      // Completion 
    final entity = DownloadResponseModel(
      filePath: result["filePath"],
      size: result["size"],
      summary: result["summary"],
    ).toEntity();

    yield DownloadCompletedEvent(entity);

    } catch (e) {
      if (file != null) {
        await local.deleteFile(file);
      }
      throw ExceptionMapper.map(e);
    }
  }

  @override
  Future<DownloadResult> processFile(String filePath) async {
    try {
      final result = await IsolateHelper.run(
        fileProcessingWorker,
        filePath,
      );

      if (result["error"] != null) {
        throw Exception(result["error"]);
      }

      return DownloadResponseModel(
        filePath: result["filePath"],
        size: result["size"],
        summary: result["summary"],
      ).toEntity();
    } catch (e) {
      throw ExceptionMapper.map(e);
    }
  }

  @override
  Future<void> cancelDownload() async {
    _isCancelled = true;
    remote.cancel();
  }
}