import '../entities/chess_evaluation.dart';
import '../repositories/chess_repository.dart';

class GetEvaluationUseCase {
  final ChessRepository repository;

  GetEvaluationUseCase(this.repository);

  Future<ChessEvaluation> call(String fen, int depth) {
    return repository.getEvaluation(fen, depth);
  }
}
