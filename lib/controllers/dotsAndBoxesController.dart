import 'package:flutter/foundation.dart';

import '../models/dotsAndBoxesModel.dart';

class DotsAndBoxesController extends ChangeNotifier {
  DotsAndBoxesController() : model = DotsAndBoxesModel();

  final DotsAndBoxesModel model;

  void drawHorizontalEdge(int row, int column) {
    if (row < 0 || row >= 4 || column < 0 || column >= 3 || model.finished) {
      return;
    }
    final edge = row * 3 + column;
    if (model.horizontalEdges[edge] != 0) return;
    model.horizontalEdges[edge] = model.turn;
    _claimAdjacentBoxes([
      if (row > 0) (row - 1) * 3 + column,
      if (row < 3) row * 3 + column,
    ]);
  }

  void drawVerticalEdge(int row, int column) {
    if (row < 0 || row >= 3 || column < 0 || column >= 4 || model.finished) {
      return;
    }
    final edge = row * 4 + column;
    if (model.verticalEdges[edge] != 0) return;
    model.verticalEdges[edge] = model.turn;
    _claimAdjacentBoxes([
      if (column > 0) row * 3 + column - 1,
      if (column < 3) row * 3 + column,
    ]);
  }

  void _claimAdjacentBoxes(List<int> boxes) {
    var completedAny = false;
    for (final box in boxes) {
      if (model.owners[box] != 0 || !_isComplete(box)) continue;
      model.owners[box] = model.turn;
      if (model.turn == 1) {
        model.score1++;
      } else {
        model.score2++;
      }
      completedAny = true;
    }
    if (!completedAny) model.turn = 3 - model.turn;
    notifyListeners();
  }

  bool _isComplete(int box) {
    final row = box ~/ 3;
    final column = box % 3;
    return model.horizontalEdges[row * 3 + column] != 0 &&
        model.horizontalEdges[(row + 1) * 3 + column] != 0 &&
        model.verticalEdges[row * 4 + column] != 0 &&
        model.verticalEdges[row * 4 + column + 1] != 0;
  }

  void restart() {
    model.horizontalEdges.fillRange(0, model.horizontalEdges.length, 0);
    model.verticalEdges.fillRange(0, model.verticalEdges.length, 0);
    model.owners.fillRange(0, model.owners.length, 0);
    model.turn = 1;
    model.score1 = 0;
    model.score2 = 0;
    notifyListeners();
  }
}
