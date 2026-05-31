import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_evaluation_usecase.dart';
import 'chess_state.dart';

class ChessCubit extends Cubit<ChessState> {
  final GetEvaluationUseCase getEvaluationUseCase;

  ChessCubit({required this.getEvaluationUseCase}) : super(ChessInitial());

  Future<void> fetchEvaluation(String fen, {int depth = 12}) async {
    emit(ChessLoading());
    try {
      final evaluation = await getEvaluationUseCase(fen, depth);
      emit(ChessMoveReceived(evaluation));
    } catch (e) {
      emit(ChessError(e.toString()));
    }
  }

  void reset() {
    emit(ChessInitial());
  }
}
