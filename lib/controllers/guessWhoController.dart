import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/guessWhoModel.dart';

class GuessWhoController extends ChangeNotifier {
  GuessWhoController({Random? random})
    : _random = random ?? Random(),
      model = GuessWhoModel(secret: 0) {
    model.secret = _random.nextInt(model.characters.length);
  }

  final Random _random;
  final GuessWhoModel model;

  void askAboutGlasses(bool hasGlasses) {
    if (model.finished) return;
    final answer = model.characters[model.secret].hasGlasses == hasGlasses;
    model.status = '對方回答：${answer ? '是' : '不是'}。選擇要排除的角色。';
    notifyListeners();
  }

  void eliminate(int index) {
    if (model.finished ||
        index < 0 ||
        index >= model.characters.length ||
        !model.removed.add(index)) {
      return;
    }
    model.status = '已排除 ${model.characters[index].name}。';
    notifyListeners();
  }

  void guess(int index) {
    if (model.finished || index < 0 || index >= model.characters.length) return;
    model.selected = index;
    model.finished = true;
    model.status = index == model.secret
        ? '猜對了！答案是 ${model.characters[index].name}。'
        : '猜錯了，答案是 ${model.characters[model.secret].name}。';
    notifyListeners();
  }

  void restart() {
    model.secret = _random.nextInt(model.characters.length);
    model.removed.clear();
    model.selected = null;
    model.finished = false;
    model.status = '先問對方是否戴眼鏡，再排除角色。';
    notifyListeners();
  }
}
