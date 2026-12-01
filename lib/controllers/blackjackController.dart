import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/blackjackModel.dart';

class BlackjackController extends ChangeNotifier {
  BlackjackController({Random? random})
    : _random = random ?? Random(),
      model = BlackjackModel();

  final Random _random;
  final BlackjackModel model;

  int handValue(List<int> hand) {
    var total = 0;
    var aces = 0;
    for (final card in hand) {
      total += card > 10
          ? 10
          : card == 1
          ? 11
          : card;
      if (card == 1) aces++;
    }
    while (total > 21 && aces > 0) {
      total -= 10;
      aces--;
    }
    return total;
  }

  String cardLabel(int value) => switch (value) {
    1 => 'A',
    11 => 'J',
    12 => 'Q',
    13 => 'K',
    _ => '$value',
  };

  void deal() {
    model.player = [_draw(), _draw()];
    model.dealer = [_draw(), _draw()];
    model.finished = false;
    model.status = '你的點數 ${handValue(model.player)}。';
    if (handValue(model.player) == 21) stand();
    notifyListeners();
  }

  void hit() {
    if (model.finished || model.player.isEmpty) return;
    model.player.add(_draw());
    if (handValue(model.player) > 21) {
      model.finished = true;
      model.status = '爆牌，莊家獲勝。';
    }
    notifyListeners();
  }

  void stand() {
    if (model.player.isEmpty) return;
    while (handValue(model.dealer) < 17) {
      model.dealer.add(_draw());
    }
    model.finished = true;
    final playerValue = handValue(model.player);
    final dealerValue = handValue(model.dealer);
    model.status = dealerValue > 21 || playerValue > dealerValue
        ? '你獲勝！'
        : playerValue == dealerValue
        ? '平手。'
        : '莊家獲勝。';
    notifyListeners();
  }

  void restart() {
    model.player = [];
    model.dealer = [];
    model.finished = false;
    model.status = '按「發牌」開始。';
    notifyListeners();
  }

  int _draw() => _random.nextInt(13) + 1;
}
