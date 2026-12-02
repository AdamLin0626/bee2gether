import 'package:flutter/foundation.dart';

import '../models/mancalaModel.dart';

class MancalaController extends ChangeNotifier {
  MancalaController() : model = MancalaModel();

  final MancalaModel model;

  bool sideEmpty(int player) => player == 1
      ? List.generate(
          6,
          (index) => model.pits[index],
        ).every((count) => count == 0)
      : List.generate(
          6,
          (index) => model.pits[index + 7],
        ).every((count) => count == 0);

  void move(int index) {
    final ownPit = model.turn == 1
        ? index >= 0 && index < 6
        : index >= 7 && index < 13;
    if (!ownPit || model.pits[index] == 0 || model.finished) return;
    var stones = model.pits[index];
    model.pits[index] = 0;
    var current = index;
    while (stones > 0) {
      current = (current + 1) % 14;
      if ((model.turn == 1 && current == 13) ||
          (model.turn == 2 && current == 6)) {
        continue;
      }
      model.pits[current]++;
      stones--;
    }
    final ownStore = model.turn == 1 ? 6 : 13;
    final ownStart = model.turn == 1 ? 0 : 7;
    final ownEnd = model.turn == 1 ? 5 : 12;
    if (current != ownStore &&
        current >= ownStart &&
        current <= ownEnd &&
        model.pits[current] == 1) {
      final opposite = 12 - current;
      if (model.pits[opposite] > 0) {
        model.pits[ownStore] += model.pits[opposite] + 1;
        model.pits[opposite] = 0;
        model.pits[current] = 0;
      }
    }
    if (sideEmpty(1) || sideEmpty(2)) {
      for (var pit = 0; pit < 6; pit++) {
        model.pits[6] += model.pits[pit];
        model.pits[pit] = 0;
        model.pits[13] += model.pits[pit + 7];
        model.pits[pit + 7] = 0;
      }
      model.finished = true;
    } else if (current != ownStore) {
      model.turn = 3 - model.turn;
    }
    notifyListeners();
  }

  void restart() {
    final fresh = MancalaModel();
    model.pits.setRange(0, 14, fresh.pits);
    model.turn = 1;
    model.finished = false;
    notifyListeners();
  }
}
