import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/yahtzeeModel.dart';

class YahtzeeController extends ChangeNotifier {
  YahtzeeController({Random? random})
    : _random = random ?? Random(),
      model = YahtzeeModel();

  final Random _random;
  final YahtzeeModel model;

  void toggleHeld(int index) {
    if (index < 0 || index >= model.dice.length || model.rollsLeft == 3) return;
    if (!model.held.add(index)) model.held.remove(index);
    notifyListeners();
  }

  void roll() {
    if (model.rollsLeft == 0) return;
    model.dice = List.generate(
      5,
      (index) => model.held.contains(index)
          ? model.dice[index]
          : _random.nextInt(6) + 1,
    );
    model.rollsLeft--;
    notifyListeners();
  }

  int scoreFor(String category) {
    final counts = List<int>.generate(
      6,
      (index) => model.dice.where((value) => value == index + 1).length,
    );
    final sum = model.dice.fold<int>(0, (total, value) => total + value);
    if (category.startsWith('數字 ')) {
      final value = int.tryParse(category.substring(3));
      if (value == null || value < 1 || value > 6) return 0;
      return counts[value - 1] * value;
    }
    if (category == '三條' && counts.any((count) => count >= 3)) return sum;
    if (category == '四條' && counts.any((count) => count >= 4)) return sum;
    if (category == '葫蘆' && counts.contains(3) && counts.contains(2)) return 25;
    if (category == '快艇' && counts.contains(5)) return 50;
    if (category == '機會') return sum;
    return 0;
  }

  bool keepScore(String category) {
    if (model.rollsLeft == 3 || model.used[model.turn].contains(category)) {
      return false;
    }
    model.scores[model.turn] += scoreFor(category);
    model.used[model.turn].add(category);
    model.turn = 1 - model.turn;
    model.rollsLeft = 3;
    model.held.clear();
    notifyListeners();
    return true;
  }

  void restart() {
    model.dice = List<int>.filled(5, 1);
    model.held.clear();
    for (final playerCategories in model.used) {
      playerCategories.clear();
    }
    model.scores.fillRange(0, model.scores.length, 0);
    model.turn = 0;
    model.rollsLeft = 3;
    notifyListeners();
  }
}
