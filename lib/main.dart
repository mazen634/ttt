// ============================================================
// FILE: lib/main.dart
// Simple Tic Tac Toe — Flutter & Dart
// Only 1 file. No external packages needed.
// Run with: flutter run
// ============================================================

import 'package:flutter/material.dart';

void main() {
  runApp(const TicTacToeApp());
}

// ── Root App ──────────────────────────────────────────────────
class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const GamePage(),
    );
  }
}

// ── Game Page ─────────────────────────────────────────────────
class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  // 9 cells: '' means empty, 'X' or 'O' means taken
  List<String> _board = List.filled(9, '');

  // Whose turn: true = X, false = O
  bool _xTurn = true;

  // '' = playing, 'X' = X won, 'O' = O won, 'Draw' = draw
  String _result = '';

  // The 3 winning cell indices (to highlight them)
  List<int> _winningCells = [];

  // Score counters
  int _xScore = 0;
  int _oScore = 0;
  int _drawScore = 0;

  // Colors
  static const Color _bgColor    = Color(0xFF121212);
  static const Color _cardColor  = Color(0xFF1E1E2E);
  static const Color _xColor     = Color(0xFF60A5FA); // blue
  static const Color _oColor     = Color(0xFFC084FC); // purple
  static const Color _dimColor   = Color(0xFF3F3F5A);

  // All possible winning index-triplets
  static const List<List<int>> _winPatterns = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // columns
    [0, 4, 8], [2, 4, 6],            // diagonals
  ];

  // ── Handle a cell tap ────────────────────────────────────────
  void _handleTap(int index) {
    // Ignore if cell is taken or game is over
    if (_board[index].isNotEmpty || _result.isNotEmpty) return;

    setState(() {
      _board[index] = _xTurn ? 'X' : 'O';

      // Check for winner
      final winner = _checkWinner();
      if (winner != null) {
        _result = winner;
        if (winner == 'X') _xScore++;
        if (winner == 'O') _oScore++;
      } else if (_board.every((c) => c.isNotEmpty)) {
        // All cells filled with no winner = draw
        _result = 'Draw';
        _drawScore++;
      } else {
        // Switch turn
        _xTurn = !_xTurn;
      }
    });
  }

  // ── Check if someone won ─────────────────────────────────────
  // Returns 'X', 'O', or null
  String? _checkWinner() {
    for (final pattern in _winPatterns) {
      final a = _board[pattern[0]];
      final b = _board[pattern[1]];
      final c = _board[pattern[2]];
      if (a.isNotEmpty && a == b && b == c) {
        _winningCells = pattern;
        return a;
      }
    }
    return null;
  }

  // ── Restart: clear board, keep scores ────────────────────────
  void _restart() {
    setState(() {
      _board = List.filled(9, '');
      _xTurn = true;
      _result = '';
      _winningCells = [];
    });
  }

  // ── Status message text ──────────────────────────────────────
  String get _statusText {
    if (_result == 'Draw')  return "It's a Draw! 🤝";
    if (_result == 'X')     return 'Player X Wins! 🎉';
    if (_result == 'O')     return 'Player O Wins! 🎉';
    return _xTurn ? "Player X's Turn" : "Player O's Turn";
  }

  Color get _statusColor {
    if (_result == 'X') return _xColor;
    if (_result == 'O') return _oColor;
    if (_result == 'Draw') return Colors.white70;
    return _xTurn ? _xColor : _oColor;
  }

  // ── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Board size: 90% of screen width, capped at 360
    final boardSize = (screenWidth * 0.90).clamp(0.0, 360.0);

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // ── Title ──────────────────────────────────────
                const Text(
                  'TIC TAC TOE',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 28),

                // ── Scoreboard ─────────────────────────────────
                _ScoreRow(
                  xScore: _xScore,
                  oScore: _oScore,
                  drawScore: _drawScore,
                  xColor: _xColor,
                  oColor: _oColor,
                  cardColor: _cardColor,
                ),

                const SizedBox(height: 28),

                // ── Status text ─────────────────────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    _statusText,
                    key: ValueKey(_statusText),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _statusColor,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ── 3×3 Board ───────────────────────────────────
                SizedBox(
                  width: boardSize,
                  height: boardSize,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      final symbol = _board[index];
                      final isWinCell = _winningCells.contains(index);

                      return GestureDetector(
                        onTap: () => _handleTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                          decoration: BoxDecoration(
                            color: isWinCell
                                ? (symbol == 'X'
                                    ? _xColor.withOpacity(0.18)
                                    : _oColor.withOpacity(0.18))
                                : _cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isWinCell
                                  ? (symbol == 'X' ? _xColor : _oColor)
                                  : _dimColor,
                              width: isWinCell ? 2 : 1,
                            ),
                          ),
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (child, anim) => ScaleTransition(
                                scale: anim,
                                child: child,
                              ),
                              child: symbol.isEmpty
                                  ? const SizedBox.shrink()
                                  : Text(
                                      symbol,
                                      key: ValueKey('$index-$symbol'),
                                      style: TextStyle(
                                        fontSize: boardSize * 0.13,
                                        fontWeight: FontWeight.bold,
                                        color: symbol == 'X' ? _xColor : _oColor,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 36),

                // ── Restart Button ──────────────────────────────
                SizedBox(
                  width: boardSize,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _restart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _cardColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: _dimColor),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Restart Game',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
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

// ── Scoreboard Widget ─────────────────────────────────────────
class _ScoreRow extends StatelessWidget {
  final int xScore;
  final int oScore;
  final int drawScore;
  final Color xColor;
  final Color oColor;
  final Color cardColor;

  const _ScoreRow({
    required this.xScore,
    required this.oScore,
    required this.drawScore,
    required this.xColor,
    required this.oColor,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ScoreBox(label: 'X', value: xScore, color: xColor, cardColor: cardColor),
        const SizedBox(width: 10),
        _ScoreBox(label: 'Draw', value: drawScore, color: Colors.white54, cardColor: cardColor),
        const SizedBox(width: 10),
        _ScoreBox(label: 'O', value: oScore, color: oColor, cardColor: cardColor),
      ],
    );
  }
}

class _ScoreBox extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final Color cardColor;

  const _ScoreBox({
    required this.label,
    required this.value,
    required this.color,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white38,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
