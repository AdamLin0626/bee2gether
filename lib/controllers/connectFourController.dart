import 'package:flutter/foundation.dart';

import '../models/connectFourModel.dart';

class ConnectFourController extends ChangeNotifier {
  ConnectFourController() : model = ConnectFourModel();

  final ConnectFourModel model;

  void drop(int column) {
    if (column < 0 || column >= 7 || model.winner != 0) return;
    var row = -1;
    for (var candidate = 5; candidate >= 0; candidate--) {
      if (model.cells[candidate * 7 + column] == 0) {
        row = candidate;
        break;
      }
    }
    if (row < 0) return;
    model.cells[row * 7 + column] = model.turn;
    model.winner = _findWinner(model.cells, 6, 7, 4);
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

  static int _findWinner(List<int> cells, int rows, int columns, int connect) {
    const directions = <(int, int)>[(0, 1), (1, 0), (1, 1), (1, -1)];
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < columns; col++) {
        final player = cells[row * columns + col];
        if (player == 0) continue;
        for (final (dr, dc) in directions) {
          var matches = true;
          for (var step = 1; step < connect; step++) {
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
