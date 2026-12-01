import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/ninetyNineModel.dart';

class NinetyNineController extends ChangeNotifier {
  NinetyNineController({Random? random})
    : _random = random ?? Random(),
      model = NinetyNineModel() {
    model.hand = List.generate(3, (_) => _drawCard());
  }

  final Random _random;
  final NinetyNineModel model;

  void play(int index) {
    if (model.finished || index < 0 || index >= model.hand.length) return;
    final card = model.hand[index];
    var effect = card > 10 ? 10 : card;
    if (card == 10) effect = -10;
    if (card == 9) effect = 0;
    if (card == 13) effect = 99 - model.total;
    final nextTotal = model.total + effect;
    if (nextTotal > 99 || nextTotal < 0) {
      if (model.turn == 1) {
        model.lives1--;
      } else {
        model.lives2--;
      }
      model.status = '玩家 ${model.turn} 失去一條命。';
      model.total = 0;
    } else {
      model.total = nextTotal;
      model.status =
          '玩家 ${model.turn} 出了 ${cardLabel(card)}，總點數 ${model.total}。';
    }
    model.hand[index] = _drawCard();
    model.turn = 3 - model.turn;
    notifyListeners();
  }

  String cardLabel(int rank) => switch (rank) {
    1 => 'A',
    11 => 'J',
    12 => 'Q',
    13 => 'K',
    _ => '$rank',
  };

  void restart() {
    model.total = 0;
    model.turn = 1;
    model.lives1 = 3;
    model.lives2 = 3;
    model.hand = List.generate(3, (_) => _drawCard());
    model.status = '輪到玩家 1 出牌。';
    notifyListeners();
  }

  int _drawCard() => _random.nextInt(13) + 1;
}
