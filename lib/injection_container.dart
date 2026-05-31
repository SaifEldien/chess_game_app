import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'features/chess_engine/data/datasources/chess_remote_datasource.dart';
import 'features/chess_engine/data/repositories/chess_repository_impl.dart';
import 'features/chess_engine/domain/repositories/chess_repository.dart';
import 'features/chess_engine/domain/usecases/get_evaluation_usecase.dart';
import 'features/chess_engine/presentation/bloc/chess_cubit.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Features - Chess Engine
  // Cubit
  sl.registerFactory(() => ChessCubit(getEvaluationUseCase: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetEvaluationUseCase(sl()));

  // Repository
  sl.registerLazySingleton<ChessRepository>(
    () => ChessRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<ChessRemoteDataSource>(
    () => ChessRemoteDataSourceImpl(dio: sl()),
  );

  // External
  sl.registerLazySingleton(() => Dio());
}
