import '../../domain/entities/chess_evaluation.dart';

class ChessEvaluationModel extends ChessEvaluation {
  const ChessEvaluationModel({
    required super.bestMove,
    required super.evaluation,
    required super.fen,
  });

  factory ChessEvaluationModel.fromJson(Map<String, dynamic> json, String fen) {
    final data = json['data'] ?? '';
    String bestMove = json['bestmove'] ?? (data.contains('bestmove') ? data.split('bestmove ')[1].split(' ')[0] : 'N/A');
    
    if (bestMove.contains('bestmove ')) {
      bestMove = bestMove.replaceFirst('bestmove ', '').trim();
    }
    
    double eval = 0.0;
    final evalStr = json['evaluation']?.toString() ?? '0.0';
    if (evalStr.contains('mate')) {
      eval = evalStr.contains('-') ? -100.0 : 100.0;
    } else {
      eval = double.tryParse(evalStr) ?? 0.0;
    }

    return ChessEvaluationModel(
      bestMove: bestMove,
      evaluation: eval,
      fen: fen,
    );
  }
}
