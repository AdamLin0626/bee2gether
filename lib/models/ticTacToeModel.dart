class TicTacToeModel {
  TicTacToeModel() : cells = List<int>.filled(9, 0);

  final List<int> cells;
  int turn = 1;
  int winner = 0; // 0 進行中、-1 平手、1/2 為勝方
}
