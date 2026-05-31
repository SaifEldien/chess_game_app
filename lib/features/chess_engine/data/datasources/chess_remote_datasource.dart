import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/chess_evaluation_model.dart';

abstract class ChessRemoteDataSource {
  Future<ChessEvaluationModel> getEvaluation(String fen, int depth);
}

class ChessRemoteDataSourceImpl implements ChessRemoteDataSource {
  final Dio dio;

  ChessRemoteDataSourceImpl({required this.dio});

  @override
  Future<ChessEvaluationModel> getEvaluation(String fen, int depth) async {
    try {
      debugPrint("REQUEST: https://stockfish.online/api/s/v2.php?fen=$fen&depth=$depth");
      final response = await dio.get(
        'https://stockfish.online/api/s/v2.php',
        queryParameters: {
          'fen': fen,
          'depth': depth,
        },
      );

      debugPrint("RESPONSE STATUS: ${response.statusCode}");
      debugPrint("RESPONSE DATA: ${response.data}");

      if (response.statusCode == 200) {
        return ChessEvaluationModel.fromJson(response.data, fen);
      } else {
        throw Exception('Failed to load evaluation');
      }
    } catch (e) {
      debugPrint("ERROR: $e");
      if (e is DioException) {
        debugPrint("DIO ERROR DATA: ${e.response?.data}");
      }
      throw Exception('Network error: $e');
    }
  }
}
