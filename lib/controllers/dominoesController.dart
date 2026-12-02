import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/dominoesModel.dart';

class DominoesController extends ChangeNotifier {
  DominoesController({Random? random})
    : _random = random ?? Random(),
      model = DominoesModel() {
    _deal();
  }

  final Random _random;
  final DominoesModel model;

  List<List<int>> _makeTiles() => [
    for (var a = 0; a <= 6; a++)
      for (var b = a; b <= 6; b++) [a, b],
  ]..shuffle(_random);

  bool canPlay(List<int> tile) =>
      tile.length == 2 &&
      (model.chain.isEmpty ||
          tile[0] == model.chain.first[0] ||
          tile[1] == model.chain.first[0] ||
          tile[0] == model.chain.last[1] ||
          tile[1] == model.chain.last[1]);

  bool play(List<int> tile) {
    final hand = model.currentHand;
    if (model.finished || tile.length != 2 || !canPlay(tile)) return false;
    final handIndex = hand.indexWhere(
      (candidate) => candidate[0] == tile[0] && candidate[1] == tile[1],
    );
    if (handIndex < 0) return false;
    hand.removeAt(handIndex);
    if (model.chain.isEmpty) {
      model.chain.add(List<int>.from(tile));
    } else if (tile[0] == model.chain.first[0]) {
      model.chain.insert(0, [tile[1], tile[0]]);
    } else if (tile[1] == model.chain.first[0]) {
      model.chain.insert(0, List<int>.from(tile));
    } else if (tile[0] == model.chain.last[1]) {
      model.chain.add(List<int>.from(tile));
    } else {
      model.chain.add([tile[1], tile[0]]);
    }
    model.finished = hand.isEmpty;
    if (!model.finished) model.turn = 3 - model.turn;
    notifyListeners();
    return true;
  }

  bool drawTile() {
    if (model.finished || model.boneyard.isEmpty) return false;
    model.currentHand.add(model.boneyard.removeLast());
    model.turn = 3 - model.turn;
    notifyListeners();
    return true;
  }

  bool passTurn() {
    if (model.finished ||
        model.boneyard.isNotEmpty ||
        model.currentHand.any(canPlay)) {
      return false;
    }
    model.turn = 3 - model.turn;
    notifyListeners();
    return true;
  }

  void restart() {
    model.chain.clear();
    model.finished = false;
    model.turn = 1;
    _deal();
    notifyListeners();
  }

  void _deal() {
    final tiles = _makeTiles();
    model.hand1 = tiles.take(7).map((tile) => List<int>.from(tile)).toList();
    model.hand2 = tiles
        .skip(7)
        .take(7)
        .map((tile) => List<int>.from(tile))
        .toList();
    model.boneyard = tiles
        .skip(14)
        .map((tile) => List<int>.from(tile))
        .toList();
  }
}
