import 'package:flutter/foundation.dart';

import '../models/reversiModel.dart';

class ReversiController extends ChangeNotifier {
  ReversiController() : model = ReversiModel();

  final ReversiModel model;
  static const _directions = <(int, int)>[
    (-1, -1),
    (-1, 0),
    (-1, 1),
    (0, -1),
    (0, 1),
    (1, -1),
    (1, 0),
    (1, 1),
  ];

  List<int> legalMoves([int? player]) => [
    for (var index = 0; index < 64; index++)
      if (_flips(index, player ?? model.turn).isNotEmpty) index,
  ];

  List<int> _flips(int index, int player) {
    if (model.cells[index] != 0) return [];
    final row = index ~/ 8;
    final col = index % 8;
    final result = <int>[];
    for (final (dr, dc) in _directions) {
      var r = row + dr;
      var c = col + dc;
      final line = <int>[];
      while (r >= 0 &&
          r < 8 &&
          c >= 0 &&
          c < 8 &&
          model.cells[r * 8 + c] == 3 - player) {
        line.add(r * 8 + c);
        r += dr;
        c += dc;
      }
      if (line.isNotEmpty &&
          r >= 0 &&
          r < 8 &&
          c >= 0 &&
          c < 8 &&
          model.cells[r * 8 + c] == player) {
        result.addAll(line);
      }
    }
    return result;
  }

  bool play(int index) {
    if (model.finished || index < 0 || index >= 64) return false;
    final flips = _flips(index, model.turn);
    if (flips.isEmpty) return false;
    model.cells[index] = model.turn;
    for (final cell in flips) {
      model.cells[cell] = model.turn;
    }
    model.turn = 3 - model.turn;
    if (legalMoves().isEmpty) {
      model.turn = 3 - model.turn;
      if (legalMoves().isEmpty || !model.cells.contains(0)) {
        model.finished = true;
      }
    }
    notifyListeners();
    return true;
  }

  void restart() {
    final fresh = ReversiModel();
    model.cells.setRange(0, 64, fresh.cells);
    model.turn = 1;
    model.finished = false;
    notifyListeners();
  }
}
