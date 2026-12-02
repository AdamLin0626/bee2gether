import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/memoryModel.dart';

class MemoryController extends ChangeNotifier {
  MemoryController({Random? random})
    : _random = random ?? Random(),
      model = MemoryModel() {
    model.cards.shuffle(_random);
  }

  final Random _random;
  final MemoryModel model;
  bool _disposed = false;
  int _roundToken = 0;

  Future<void> flip(int index) async {
    if (index < 0 ||
        index >= model.cards.length ||
        model.checking ||
        model.matched.contains(index) ||
        model.open.contains(index)) {
      return;
    }
    model.open.add(index);
    if (model.first == null) {
      model.first = index;
      notifyListeners();
      return;
    }
    final first = model.first!;
    final roundToken = _roundToken;
    model.checking = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (_disposed || roundToken != _roundToken) return;
    if (model.cards[first] == model.cards[index]) {
      model.matched.addAll([first, index]);
      if (model.turn == 1) {
        model.score1++;
      } else {
        model.score2++;
      }
    } else {
      model.open.removeAll([first, index]);
      model.turn = 3 - model.turn;
    }
    model.first = null;
    model.checking = false;
    notifyListeners();
  }

  void restart() {
    _roundToken++;
    model.cards = [
      '🐝',
      '🍯',
      '🌻',
      '🍓',
      '🌙',
      '💛',
      '🐝',
      '🍯',
      '🌻',
      '🍓',
      '🌙',
      '💛',
    ]..shuffle(_random);
    model.open.clear();
    model.matched.clear();
    model.first = null;
    model.turn = 1;
    model.score1 = 0;
    model.score2 = 0;
    model.checking = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
