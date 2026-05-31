import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_chess_board/flutter_chess_board.dart' hide Color;
import 'package:audioplayers/audioplayers.dart';
import '../bloc/chess_cubit.dart';
import '../bloc/chess_state.dart';
import '../widgets/evaluation_bar.dart';

class ChessPage extends StatefulWidget {
  const ChessPage({super.key});

  @override
  State<ChessPage> createState() => _ChessPageState();
}

class _ChessPageState extends State<ChessPage> {
  late ChessBoardController controller;
  late AudioPlayer _audioPlayer;
  bool isVsComputer = false;
  bool isProcessingComputerMove = false;
  String? lastFen;
  Timer? _debounce;
  double _currentEvaluation = 0.0;
  int cpuDepth = 12;

  @override
  void initState() {
    super.initState();
    controller = ChessBoardController();
    _audioPlayer = AudioPlayer();
    controller.addListener(_onBoardChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playSound() async {
    try {
      await _audioPlayer.play(UrlSource('https://github.com/ornicar/lila/raw/master/public/sound/standard/Move.mp3'));
    } catch (e) {
      debugPrint("Error playing sound: $e");
    }
  }

  void _onBoardChanged() {
    final fen = controller.getFen();
    if (fen == lastFen) return;
    lastFen = fen;

    _playSound();

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.read<ChessCubit>().fetchEvaluation(fen, depth: cpuDepth);
      }
    });
  }

  String _getWhoseTurn(String fen) {
    try {
      final parts = fen.split(' ');
      if (parts.length > 1) {
        return parts[1] == 'w' ? "White's Turn" : "Black's Turn";
      }
    } catch (_) {}
    return "White's Turn";
  }

  void _handleComputerMove(String uciMove) {
    if (isVsComputer && !isProcessingComputerMove) {
      final fenParts = controller.getFen().split(' ');
      if (fenParts.length > 1 && fenParts[1] == 'b') {
        setState(() => isProcessingComputerMove = true);
        
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (!mounted || !isVsComputer) return;
          try {
            final from = uciMove.substring(0, 2);
            final to = uciMove.substring(2, 4);
            controller.makeMove(from: from, to: to);
          } catch (e) {
            debugPrint("Invalid computer move: $uciMove");
          } finally {
            if (mounted) setState(() => isProcessingComputerMove = false);
          }
        });
      }
    }
  }

  String _getPieceName(String code) {
    return switch (code.toLowerCase()) {
      'p' => 'Pawn',
      'n' => 'Knight',
      'b' => 'Bishop',
      'r' => 'Rook',
      'q' => 'Queen',
      'k' => 'King',
      _ => 'Piece',
    };
  }

  IconData _getPieceIcon(String code) {
    return switch (code.toLowerCase()) {
      'p' => Icons.person,
      'n' => Icons.extension,
      'b' => Icons.brush,
      'r' => Icons.fort,
      'q' => Icons.stars,
      'k' => Icons.military_tech,
      _ => Icons.help_outline,
    };
  }

  String _getPieceAtSquare(String fen, String square) {
    try {
      if (square.length < 2) return '.';
      final board = fen.split(' ')[0];
      final ranks = board.split('/');
      final file = square[0].toLowerCase().codeUnitAt(0) - 'a'.codeUnitAt(0);
      final rankIdx = 8 - int.parse(square[1]);
      
      if (rankIdx < 0 || rankIdx >= ranks.length) return '.';
      
      final rankStr = ranks[rankIdx];
      int currentFile = 0;
      for (var i = 0; i < rankStr.length; i++) {
        final char = rankStr[i];
        if (RegExp(r'[0-9]').hasMatch(char)) {
          currentFile += int.parse(char);
        } else {
          if (currentFile == file) return char;
          currentFile++;
        }
      }
    } catch (_) {}
    return '.';
  }

  String _getEvaluationDescription(double eval) {
    if (eval.abs() < 0.5) return "Drawish / Equal";
    if (eval > 0) {
      if (eval > 3.0) return "White is winning";
      if (eval > 1.5) return "Strong advantage for White";
      return "Slight advantage for White";
    } else {
      if (eval < -3.0) return "Black is winning";
      if (eval < -1.5) return "Strong advantage for Black";
      return "Slight advantage for Black";
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 900;

    return Scaffold(
      body: Stack(
        children: [
          // Background Base
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A241A), Color(0xFF05120D)],
              ),
            ),
          ),
          // Decorative Blobs
          Positioned(
            top: -100,
            right: -100,
            child: _buildBlob(300, const Color(0xFFB7924F).withValues(alpha: 0.05)),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _buildBlob(250, const Color(0xFFFBD928).withValues(alpha: 0.03)),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: isDesktop 
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: _buildBoardSection()),
                          Expanded(flex: 2, child: _buildAnalyticsPanel()),
                        ],
                      )
                    : SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            _buildBoardSection(),
                            _buildAnalyticsPanel(),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child, EdgeInsetsGeometry? padding, double borderRadius = 32}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.06),
                Colors.white.withValues(alpha: 0.01),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final currentFen = controller.getFen();
    final turnText = _getWhoseTurn(currentFen);
    final isWhiteTurn = turnText.contains("White");

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: const Color(0xFFB7924F),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'CHESS ANALYTICS',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      letterSpacing: 2.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const SizedBox(width: 16),
                  Container(
                    height: 6,
                    width: 6,
                    decoration: BoxDecoration(
                      color: isWhiteTurn ? Colors.white : Colors.black,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (isWhiteTurn ? Colors.white : Colors.black).withValues(alpha: 0.5),
                          blurRadius: 4,
                        )
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    turnText.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _buildGlassContainer(
            borderRadius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(
                  isVsComputer ? Icons.smart_toy_rounded : Icons.person_outline_rounded,
                  color: const Color(0xFFFBD928),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  isVsComputer ? "AI MODE" : "PVP MODE",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildBoardSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildGlassContainer(
            padding: const EdgeInsets.all(16),
            borderRadius: 24,
            child: AspectRatio(
              aspectRatio: 1,
              child: Row(
                children: [
                  BlocBuilder<ChessCubit, ChessState>(
                    builder: (context, state) {
                      if (state is ChessMoveReceived) {
                        _currentEvaluation = state.evaluation.evaluation;
                      }
                      return EvaluationBar(evaluation: _currentEvaluation);
                    },
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              _buildRankLabels(),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.4),
                                        blurRadius: 25,
                                        spreadRadius: -5,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: ChessBoard(
                                      controller: controller,
                                      boardColor: BoardColor.green,
                                      boardOrientation: PlayerColor.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildFileLabels(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankLabels() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(8, (index) => 8 - index)
          .map((rank) => Text(
                rank.toString(),
                style: TextStyle(
                  color: const Color(0xFFB7924F).withValues(alpha: 0.6),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ))
          .toList(),
    );
  }

  Widget _buildFileLabels() {
    return Padding(
      padding: const EdgeInsets.only(left: 30.0, top: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H']
            .map((file) => Text(
                  file,
                  style: TextStyle(
                    color: const Color(0xFFB7924F).withValues(alpha: 0.6),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildAnalyticsPanel() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: _buildGlassContainer(
        padding: const EdgeInsets.all(24),
        child: BlocConsumer<ChessCubit, ChessState>(
          listener: (context, state) {
            if (state is ChessMoveReceived && isVsComputer) {
              _handleComputerMove(state.evaluation.bestMove);
            }
          },
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "ENGINE STATUS",
                          style: TextStyle(
                            color: Color(0xFFB7924F),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              isVsComputer ? "CPU ACTIVE" : "ANALYSIS ONLY",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (state is ChessLoading || isProcessingComputerMove) ...[
                              const SizedBox(width: 12),
                              const SizedBox(
                                width: 10,
                                height: 10,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFFBD928),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    Switch(
                      value: isVsComputer,
                      onChanged: (val) => setState(() => isVsComputer = val),
                      activeTrackColor: const Color(0xFFFBD928).withValues(alpha: 0.3),
                      activeThumbColor: const Color(0xFFFBD928),
                      inactiveThumbColor: Colors.white24,
                      inactiveTrackColor: Colors.white10,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(color: Colors.white10, height: 1),
                const SizedBox(height: 24),
                const Text(
                  "SEARCH DEPTH",
                  style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                Row(
                  children: [
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                        ),
                        child: Slider(
                          value: cpuDepth.toDouble(),
                          min: 5,
                          max: 18,
                          divisions: 13,
                          activeColor: const Color(0xFFB7924F),
                          inactiveColor: Colors.white10,
                          onChanged: (val) {
                            setState(() => cpuDepth = val.toInt());
                          },
                          onChangeEnd: (val) {
                             context.read<ChessCubit>().fetchEvaluation(controller.getFen(), depth: cpuDepth);
                          },
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB7924F).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        cpuDepth.toString(),
                        style: const TextStyle(color: Color(0xFFB7924F), fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (state is ChessMoveReceived) ...[
                  _buildStatCard(
                    "POSITIONAL EVAL", 
                    "${state.evaluation.evaluation > 0 ? '+' : ''}${state.evaluation.evaluation.toStringAsFixed(1)}", 
                    _getEvaluationDescription(state.evaluation.evaluation)
                  ),
                  const SizedBox(height: 24),
                  const Text("BEST CONTINUATION", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  const SizedBox(height: 12),
                  _buildDetailedMoveCard(state.evaluation.bestMove, state.evaluation.fen),
                ] else if (state is ChessLoading && _currentEvaluation == 0.0) ...[
                   const Center(child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(color: Color(0xFFB7924F)),
                  )),
                ],
                const SizedBox(height: 32),
                Row(
                  children: [
                    _buildActionButton(
                      icon: Icons.undo_rounded,
                      label: "UNDO",
                      onPressed: () {
                         controller.undoMove();
                         if (isVsComputer) controller.undoMove();
                      },
                      isPrimary: false,
                    ),
                    const SizedBox(width: 16),
                    _buildActionButton(
                      icon: Icons.refresh_rounded,
                      label: "RESET",
                      onPressed: () {
                        controller.resetBoard();
                        context.read<ChessCubit>().reset();
                        setState(() {
                          _currentEvaluation = 0.0;
                          isProcessingComputerMove = false;
                        });
                      },
                      isPrimary: true,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, String subtext) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  subtext.toUpperCase(), 
                  style: TextStyle(
                    color: const Color(0xFFFBD928).withValues(alpha: 0.8), 
                    fontSize: 10, 
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedMoveCard(String uci, String fen) {
    final cleanUci = uci.split(' ').last.toLowerCase();
    if (cleanUci.length < 4) return const SizedBox();
    
    final fromSquare = cleanUci.substring(0, 2);
    final toSquare = cleanUci.substring(2, 4);
    final pieceCode = _getPieceAtSquare(fen, fromSquare);
    final targetPiece = _getPieceAtSquare(fen, toSquare);
    final isCapture = targetPiece != '.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB7924F), Color(0xFF8A6E3C)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: const Color(0xFFB7924F).withValues(alpha: 0.2), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_getPieceIcon(pieceCode), color: const Color(0xFF0A241A), size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getPieceName(pieceCode).toUpperCase(),
                  style: const TextStyle(color: Color(0xFF0A241A), fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5),
                ),
                Text(
                  isCapture ? "CAPTURES ${toSquare.toUpperCase()}" : "MOVES TO ${toSquare.toUpperCase()}",
                  style: TextStyle(color: const Color(0xFF0A241A).withValues(alpha: 0.7), fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFF0A241A),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.keyboard_arrow_right_rounded, color: Color(0xFFB7924F), size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required VoidCallback onPressed, required bool isPrimary}) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: isPrimary ? const Color(0xFFB7924F) : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isPrimary ? Colors.transparent : Colors.white10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: isPrimary ? const Color(0xFF0A241A) : Colors.white70, size: 18),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isPrimary ? const Color(0xFF0A241A) : Colors.white70,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
