class ChessModel {
  ChessModel()
    : board = [
        ...'rnbqkbnr'.split(''),
        ...List<String>.filled(8, 'p'),
        ...List<String>.filled(32, ''),
        ...List<String>.filled(8, 'P'),
        ...'RNBQKBNR'.split(''),
      ];

  final List<String> board;
  int turn = 1;
  int? selected;
  int? enPassantTarget;
  bool whiteKingSideCastle = true;
  bool whiteQueenSideCastle = true;
  bool blackKingSideCastle = true;
  bool blackQueenSideCastle = true;
  String status = 'game.chess.initial';
  bool finished = false;
  bool isCurrentPlayerInCheck = false;
}
