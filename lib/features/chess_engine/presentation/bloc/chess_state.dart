import 'package:equatable/equatable.dart';
import '../../domain/entities/chess_evaluation.dart';

abstract class ChessState extends Equatable {
  const ChessState();

  @override
  List<Object?> get props => [];
}

class ChessInitial extends ChessState {}

class ChessLoading extends ChessState {}

class ChessMoveReceived extends ChessState {
  final ChessEvaluation evaluation;

  const ChessMoveReceived(this.evaluation);

  @override
  List<Object?> get props => [evaluation];
}

class ChessError extends ChessState {
  final String message;

  const ChessError(this.message);

  @override
  List<Object?> get props => [message];
}
