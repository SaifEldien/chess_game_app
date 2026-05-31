import '../entities/chess_evaluation.dart';

abstract class ChessRepository {
  Future<ChessEvaluation> getEvaluation(String fen, int depth);
}
