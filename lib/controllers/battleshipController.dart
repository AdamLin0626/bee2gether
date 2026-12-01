import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/battleshipModel.dart';

class BattleshipController extends ChangeNotifier {
  BattleshipController({Random? random})
    : _random = random ?? Random(),
      model = BattleshipModel();

  final Random _random;
  final BattleshipModel model;

  void fire(int index) {
    if (index < 0 || index >= 64 || model.finished || !model.shots.add(index)) {
      return;
    }
    if (model.enemyShips.contains(index)) {
      model.hitCount++;
      model.status = '命中！';
    } else {
      model.status = '未命中。';
    }
    if (model.hitCount >= model.enemyShips.length) {
      model.finished = true;
      model.status = '你找到所有船艦，獲勝！';
      notifyListeners();
      return;
    }
    var shot = _random.nextInt(64);
    while (model.enemyShots.contains(shot)) {
      shot = _random.nextInt(64);
    }
    model.enemyShots.add(shot);
    if (model.playerShips.contains(shot)) model.lostCount++;
    if (model.lostCount >= model.playerShips.length) {
      model.finished = true;
      model.status = '你的船艦全被擊中，對手獲勝。';
    }
    notifyListeners();
  }

  void restart() {
    model.shots.clear();
    model.enemyShots.clear();
    model.hitCount = 0;
    model.lostCount = 0;
    model.status = '點擊敵方海域發射。';
    model.finished = false;
    notifyListeners();
  }
}
