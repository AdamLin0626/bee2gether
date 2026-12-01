import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/liarsDiceModel.dart';

class LiarsDiceController extends ChangeNotifier {
  LiarsDiceController({Random? random})
    : _random = random ?? Random(),
      model = LiarsDiceModel() {
    _rollDice();
  }

  final Random _random;
  final LiarsDiceModel model;

  void bid(int face) {
    if (face < 1 || face > 6) return;
    model.bidCount++;
    model.bidFace = face;
    model.turn = 3 - model.turn;
    model.status = '玩家 ${model.turn}：提高數量或點數，或提出質疑。';
    notifyListeners();
  }

  bool challenge() {
    if (model.bidCount == 0) return false;
    final count = [
      ...model.dice1,
      ...model.dice2,
    ].where((die) => die == model.bidFace).length;
    final challenger = model.turn;
    final bidder = 3 - challenger;
    model.status = count >= model.bidCount
        ? '玩家 $bidder 的喊價成立（實際 $count 顆）。'
        : '玩家 $challenger 質疑成功（實際 $count 顆）。';
    model.turn = count >= model.bidCount ? bidder : challenger;
    _rollDice();
    notifyListeners();
    return true;
  }

  void newRound() {
    model.turn = 1;
    model.status = '玩家 1 先喊價。';
    _rollDice();
    notifyListeners();
  }

  void restart() => newRound();

  void _rollDice() {
    model.dice1 = List.generate(5, (_) => _random.nextInt(6) + 1);
    model.dice2 = List.generate(5, (_) => _random.nextInt(6) + 1);
    model.bidCount = 0;
    model.bidFace = 0;
  }
}
