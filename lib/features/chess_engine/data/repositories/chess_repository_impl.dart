import '../../domain/entities/chess_evaluation.dart';
import '../../domain/repositories/chess_repository.dart';
import '../datasources/chess_remote_datasource.dart';

class ChessRepositoryImpl implements ChessRepository {
  final ChessRemoteDataSource remoteDataSource;

  ChessRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ChessEvaluation> getEvaluation(String fen, int depth) async {
    return await remoteDataSource.getEvaluation(fen, depth);
  }
}
