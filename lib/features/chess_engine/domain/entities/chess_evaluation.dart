import 'package:equatable/equatable.dart';

class ChessEvaluation extends Equatable {
  final String bestMove;
  final double evaluation;
  final String fen;

  const ChessEvaluation({
    required this.bestMove,
    required this.evaluation,
    required this.fen,
  });

  @override
  List<Object?> get props => [bestMove, evaluation, fen];
}
