import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/debounce.dart';
import '../../../../core/utils/validators.dart';

import '../../domain/entities/download_event.dart';
import '../../domain/usecases/download_large_file_usecase.dart';

import 'download_state.dart';

class DownloadCubit extends Cubit<DownloadState> {
  final DownloadLargeFileUseCase downloadUseCase;

  final Debouncer _debouncer =
      Debouncer(milliseconds: AppConstants.debounceMs);

  StreamSubscription<DownloadEvent>? _subscription;

  int _requestId = 0;
  int _activeRequestId = 0;

  bool _isFinished = false;

  DownloadCubit({
    required this.downloadUseCase,
  }) : super(DownloadInitial());

  void startDownload(String url) {
    if (!Validators.isValidUrl(url)) {
      emit(const ErrorState(InvalidUrlFailure()));
      return;
    }

    _debouncer.run(() {
      _executeDownload(url);
    });
  }

  void _executeDownload(String url) {
    _subscription?.cancel();

    final currentId = ++_requestId;
    _activeRequestId = currentId;
    _isFinished = false;

    if (!isClosed) emit(DownloadInitial());

    try {
      final stream = downloadUseCase(url);

      _subscription = stream.listen(
        (event) {
          if (_isStale(currentId)) return;

          if (event is DownloadProgressEvent) {
            if (!isClosed) emit(Downloading(event.progress));
          } else if (event is DownloadProcessingEvent) {
            if (!isClosed) emit(Processing());
          } else if (event is DownloadCompletedEvent) {
            if (_isFinished) return;
            _isFinished = true;

            if (!isClosed) emit(Completed(event.result));
          }
        },
        onError: (error) {
          if (_isStale(currentId)) return;

          if (_isFinished) return;
          _isFinished = true;

          if (!isClosed) {
            emit(ErrorState(_mapFailure(error)));
          }
        },
      );
    } catch (e) {
      if (!isClosed) {
        emit(ErrorState(_mapFailure(e)));
      }
    }
  }

  Future<void> cancel() async {
    try {
      await _subscription?.cancel();
      await downloadUseCase.repository.cancelDownload();

      if (_isFinished) return;
      _isFinished = true;

      if (!isClosed) emit(Cancelled());
    } catch (e) {
      if (!isClosed) {
        emit(ErrorState(_mapFailure(e)));
      }
    }
  }

  void retry(String url) {
    startDownload(url);
  }

  bool _isStale(int id) => id != _activeRequestId;

  Failure _mapFailure(dynamic e) {
    if (e is Failure) return e;
    return UnknownFailure(e.toString());
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}