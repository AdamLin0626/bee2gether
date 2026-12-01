import 'package:flutter/foundation.dart';

import '../models/dotsAndBoxesModel.dart';

class DotsAndBoxesController extends ChangeNotifier {
  DotsAndBoxesController() : model = DotsAndBoxesModel();

  final DotsAndBoxesModel model;

  /// Claims one side for [box]. The reference game stores a side count per box.
  void drawSideForBox(int box) {
    if (box < 0 || box >= model.owners.length || model.owners[box] != 0) return;
    model.lines[box]++;
    if (model.lines[box] >= 4) {
      model.owners[box] = model.turn;
      if (model.turn == 1) {
        model.score1++;
      } else {
        model.score2++;
      }
    } else {
      model.turn = 3 - model.turn;
    }
    notifyListeners();
  }

  void restart() {
    model.lines.fillRange(0, model.lines.length, 0);
    model.owners.fillRange(0, model.owners.length, 0);
    model.turn = 1;
    model.score1 = 0;
    model.score2 = 0;
    notifyListeners();
  }
}
