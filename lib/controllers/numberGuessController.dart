import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/numberGuessModel.dart';

class NumberGuessController extends ChangeNotifier {
  NumberGuessController({Random? random})
    : _random = random ?? Random(),
      model = NumberGuessModel(secret: '') {
    model.secret = _makeSecret(_random);
  }

  final Random _random;
  final NumberGuessModel model;

  static String _makeSecret(Random random) {
    final digits = List.generate(10, (index) => '$index')..shuffle(random);
    return digits.take(4).join();
  }

  void addDigit(String digit) {
    if (model.finished ||
        digit.length != 1 ||
        int.tryParse(digit) == null ||
        model.input.length >= 4 ||
        model.input.contains(digit)) {
      return;
    }
    model.input += digit;
    notifyListeners();
  }

  void clearInput() {
    if (model.input.isEmpty) return;
    model.input = '';
    notifyListeners();
  }

  void backspace() {
    if (model.input.isEmpty) return;
    model.input = model.input.substring(0, model.input.length - 1);
    notifyListeners();
  }

  bool submit() {
    if (model.finished ||
        model.input.length != 4 ||
        model.input.split('').toSet().length != 4) {
      return false;
    }
    final exact = List.generate(
      4,
      (i) => model.secret[i] == model.input[i],
    ).where((matched) => matched).length;
    final included =
        model.input.split('').where(model.secret.contains).length - exact;
    model.history.insert(
      0,
      NumberGuessEntry(guess: model.input, result: '$exact A $included B'),
    );
    model.finished = exact == 4;
    model.input = '';
    notifyListeners();
    return true;
  }

  void restart() {
    model.secret = _makeSecret(_random);
    model.input = '';
    model.history.clear();
    model.finished = false;
    notifyListeners();
  }
}
