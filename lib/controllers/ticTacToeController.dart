import 'package:flutter/foundation.dart';

import '../models/ticTacToeModel.dart';

class TicTacToeController extends ChangeNotifier {
  TicTacToeController() : model = TicTacToeModel();

  final TicTacToeModel model;

  void play(int index) {
    if (index < 0 ||
        index >= model.cells.length ||
        model.winner != 0 ||
        model.cells[index] != 0) {
      return;
    }
    model.cells[index] = model.turn;
    model.winner = _findWinner(model.cells, 3, 3);
    if (model.winner == 0 && !model.cells.contains(0)) model.winner = -1;
    if (model.winner == 0) model.turn = 3 - model.turn;
    notifyListeners();
  }

  void restart() {
    model.cells.fillRange(0, model.cells.length, 0);
    model.turn = 1;
    model.winner = 0;
    notifyListeners();
  }

  static int _findWinner(List<int> cells, int rows, int columns) {
    const directions = <(int, int)>[(0, 1), (1, 0), (1, 1), (1, -1)];
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < columns; col++) {
        final player = cells[row * columns + col];
        if (player == 0) continue;
        for (final (dr, dc) in directions) {
          var matches = true;
          for (var step = 1; step < 3; step++) {
            final r = row + dr * step;
            final c = col + dc * step;
            if (r < 0 ||
                r >= rows ||
                c < 0 ||
                c >= columns ||
                cells[r * columns + c] != player) {
              matches = false;
              break;
            }
          }
          if (matches) return player;
        }
      }
    }
    return 0;
  }
}
