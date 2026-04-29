import 'package:downloading_file_with_progress/features/download/data/datasources/local_data_source_mobile.dart';
import 'package:get_it/get_it.dart';

import '../core/network/api_client.dart';

import '../features/download/data/datasources/remote_data_source.dart';
import '../features/download/data/datasources/local_data_source.dart';
import '../features/download/data/repositories/download_repository_impl.dart';

import '../features/download/domain/repositories/download_repository.dart';
import '../features/download/domain/usecases/download_large_file_usecase.dart';
import '../features/download/domain/usecases/process_downloaded_file_usecase.dart';

import '../features/download/presentation/cubit/download_cubit.dart';



final sl = GetIt.instance;

Future<void> init() async {
  /// CORE
  sl.registerLazySingleton(() => ApiClient());

  /// DATASOURCES
  sl.registerLazySingleton(() => RemoteDataSource(sl()));
  sl.registerLazySingleton<LocalDataSource>(
  () => LocalDataSourceImpl(),
);

  /// REPOSITORY
  sl.registerLazySingleton<DownloadRepository>(
    () => DownloadRepositoryImpl(
      remote: sl(),
      local: sl(),
    ),
  );

  /// USECASES
  sl.registerLazySingleton(() => DownloadLargeFileUseCase(sl()));
  sl.registerLazySingleton(() => ProcessDownloadedFileUseCase(sl()));

  /// CUBIT
  sl.registerFactory(
    () => DownloadCubit(
      downloadUseCase: sl(),
      // processUseCase: sl(),
    ),
  );
}