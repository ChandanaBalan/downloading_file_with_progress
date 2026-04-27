import 'dart:async';
import 'package:downloading_file_with_progress/core/constants/app_constants.dart';
import 'package:downloading_file_with_progress/core/errors/failures.dart';
import 'package:downloading_file_with_progress/core/utils/debounce.dart';
import 'package:downloading_file_with_progress/features/download/domain/entities/download_event.dart';
import 'package:downloading_file_with_progress/features/download/domain/usecases/download_large_file_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import 'download_state.dart';

class DownloadCubit extends Cubit<DownloadState> {
  final DownloadLargeFileUseCase downloadUseCase;

  // Debounce for duplicate taps
  final Debouncer _debouncer =
      Debouncer(milliseconds: AppConstants.debounceMs);

  // Stream subscription
  StreamSubscription<DownloadEvent>? _subscription;

  // Request tracking for stale result protection
  int _requestId = 0;
  int _activeRequestId = 0;

  DownloadCubit({
    required this.downloadUseCase,
  }) : super(DownloadInitial());

  // Start Download 
  void startDownload(String url) {
    _debouncer.run(() {
      _executeDownload(url);
    });
  }

  void _executeDownload(String url) {
    // Cancel any previous subscription
    _subscription?.cancel();

    final currentId = ++_requestId;
    _activeRequestId = currentId;

    emit(DownloadInitial());

    try {
      final stream = downloadUseCase(url);

      _subscription = stream.listen(
        (event) {
          /// Ignore stale events
          if (_isStale(currentId)) return;

          if (event is DownloadProgressEvent) {
            emit(Downloading(event.progress));
          }

          else if (event is DownloadProcessingEvent) {
            emit(Processing());
          }

          else if (event is DownloadCompletedEvent) {
            emit(Completed(event.result));
          }
        },

        // ERROR HANDLING
        onError: (error) {
          if (_isStale(currentId)) return;

          emit(ErrorState(_mapFailure(error)));
        },
      );
    } catch (e) {
      emit(ErrorState(_mapFailure(e)));
    }
  }

  // Cancel Download 
  Future<void> cancel() async {
    try {
      /// Cancel stream
      await _subscription?.cancel();

      /// IMPORTANT: cancel repository operation
      await downloadUseCase.repository.cancelDownload();

      emit(Cancelled());
    } catch (e) {
      emit(ErrorState(_mapFailure(e)));
    }
  }
  // Retry 
  void retry(String url) {
    startDownload(url);
  }

  // Stale Check 
  bool _isStale(int id) => id != _activeRequestId;

  // Failure mapping 
  
  Failure _mapFailure(dynamic e) {
    if (e is Failure) return e;
    return UnknownFailure(e.toString());
  }

 // Lifecycle Safety 
  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}