import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/exception_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/isolate_helper.dart';
import '../../../../core/utils/validators.dart';

import '../datasources/local_data_source.dart';
import '../datasources/remote_data_source.dart';
import '../isolate/file_processing_worker.dart';
import '../models/download_response_model.dart';

import '../../domain/entities/download_event.dart';
import '../../domain/entities/download_result.dart';
import '../../domain/entities/progress_info.dart';
import '../../domain/repositories/download_repository.dart';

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

    /// URL validation
    if (!Validators.isValidUrl(url)) {
      yield* Stream.error(const InvalidUrlFailure());
      return;
    }

    try {
      final total = await remote.getContentLength(url);

      /// Init storage
      await local.init();

      int received = 0;

      /// STREAM DOWNLOAD
      await for (final chunk in remote.downloadStream(url)) {
        if (_isCancelled || currentId != _activeOperationId) return;

        received += chunk.length;

        await local.writeChunk(chunk);

        yield DownloadProgressEvent(
          ProgressInfo(received: received, total: total),
        );
      }

      /// CANCEL CHECK
      if (_isCancelled) {
        await local.clear();
        yield* Stream.error(const DownloadCancelledFailure());
        return;
      }

      /// PROCESSING STATE
      yield const DownloadProcessingEvent();

      final data = local.getData();

      if (data == null) {
        throw Exception("No data available for processing");
      }

      /// PLATFORM-SAFE PROCESSING
      final result = kIsWeb
          ? await _processDirectly(data)
          : await IsolateHelper.run(
              fileProcessingWorker,
              data,
            );

      if (_isCancelled || currentId != _activeOperationId) return;

      if (result["error"] != null) {
        throw Exception(result["error"]);
      }

      final entity = DownloadResponseModel(
        filePath: result["filePath"],
        size: result["size"],
        summary: result["summary"],
      ).toEntity();

      yield DownloadCompletedEvent(entity);
    } catch (e) {
      await local.clear();

      final failure = ExceptionMapper.map(e);
      yield* Stream.error(failure);
    }
  }

  /// ✅ WEB SAFE PROCESSING
  Future<Map<String, dynamic>> _processDirectly(dynamic data) async {
    try {
      int size = 0;

      if (data is Uint8List) {
        size = data.length;
      } else {
        throw Exception("Unsupported data type for web processing");
      }

      /// simulate heavy work
      await Future.delayed(const Duration(seconds: 2));

      return {
        "filePath": "web-memory",
        "size": size,
        "summary": "Processed file of size $size bytes",
      };
    } catch (e) {
      return {"error": "Processing error"};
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