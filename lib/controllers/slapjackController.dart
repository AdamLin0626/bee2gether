import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/slapjackModel.dart';

class SlapjackController extends ChangeNotifier {
  SlapjackController({Random? random})
    : _random = random ?? Random(),
      model = SlapjackModel() {
    _reset();
  }

  final Random _random;
  final SlapjackModel model;

  void playCard() {
    if (model.deck.isEmpty || model.awaitSlap) return;
    final card = model.deck.removeLast();
    model.pile.add(card);
    model.awaitSlap = card == 11;
    if (model.awaitSlap) {
      model.status = '翻到 J！玩家 1 或玩家 2 快拍牌堆。';
    } else {
      model.turn = 3 - model.turn;
      model.status = '玩家 ${model.turn} 的回合。剩餘 ${model.deck.length} 張。';
    }
    if (model.deck.isEmpty && !model.awaitSlap) {
      model.status = '牌已翻完，玩家 1：${model.score1} 張，玩家 2：${model.score2} 張。';
    }
    notifyListeners();
  }

  bool slap(int player) {
    if (!model.awaitSlap || (player != 1 && player != 2)) return false;
    if (player == 1) {
      model.score1 += model.pile.length;
    } else {
      model.score2 += model.pile.length;
    }
    model.pile.clear();
    model.awaitSlap = false;
    model.turn = player;
    model.status = '玩家 $player 收下牌堆。玩家 1：${model.score1}，玩家 2：${model.score2}。';
    notifyListeners();
    return true;
  }

  void restart() {
    _reset();
    notifyListeners();
  }

  void _reset() {
    model.deck = List.generate(52, (index) => index % 13 + 1)..shuffle(_random);
    model.pile.clear();
    model.turn = 1;
    model.score1 = 0;
    model.score2 = 0;
    model.awaitSlap = false;
    model.status = '翻牌，看到 J 就拍牌堆。';
  }
}
