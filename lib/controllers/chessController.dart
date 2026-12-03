import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/chessModel.dart';

class ChessController extends ChangeNotifier {
  ChessController() : model = ChessModel();

  final ChessModel model;

  bool canMove(int from, int to) {
    if (from < 0 || from >= 64 || to < 0 || to >= 64 || from == to) {
      return false;
    }
    final piece = model.board[from];
    final target = model.board[to];
    if (piece.isEmpty ||
        (target.isNotEmpty && _isWhite(piece) == _isWhite(target))) {
      return false;
    }
    final row = from ~/ 8;
    final col = from % 8;
    final targetRow = to ~/ 8;
    final targetCol = to % 8;
    final dr = targetRow - row;
    final dc = targetCol - col;
    final type = piece.toLowerCase();
    if (type == 'p') {
      final direction = _isWhite(piece) ? -1 : 1;
      if (dc == 0 && target.isEmpty && dr == direction) return true;
      if (dc == 0 &&
          target.isEmpty &&
          dr == direction * 2 &&
          row == (_isWhite(piece) ? 6 : 1) &&
          model.board[(row + direction) * 8 + col].isEmpty) {
        return true;
      }
      return dr == direction && dc.abs() == 1 && target.isNotEmpty;
    }
    if (type == 'n') {
      return (dr.abs() == 2 && dc.abs() == 1) ||
          (dr.abs() == 1 && dc.abs() == 2);
    }
    if (type == 'k') return dr.abs() <= 1 && dc.abs() <= 1;
    final straight = dr == 0 || dc == 0;
    final diagonal = dr.abs() == dc.abs();
    if ((type == 'r' && !straight) ||
        (type == 'b' && !diagonal) ||
        (type == 'q' && !straight && !diagonal)) {
      return false;
    }
    final steps = max(dr.abs(), dc.abs());
    final stepRow = dr == 0 ? 0 : dr ~/ dr.abs();
    final stepCol = dc == 0 ? 0 : dc ~/ dc.abs();
    for (var step = 1; step < steps; step++) {
      if (model
          .board[(row + stepRow * step) * 8 + col + stepCol * step]
          .isNotEmpty) {
        return false;
      }
    }
    return true;
  }

  void selectOrMove(int index) {
    if (model.finished || index < 0 || index >= 64) return;
    final piece = model.board[index];
    if (model.selected == null) {
      if (piece.isNotEmpty && _isWhite(piece) == (model.turn == 1)) {
        model.selected = index;
        notifyListeners();
      }
      return;
    }
    if (piece.isNotEmpty && _isWhite(piece) == (model.turn == 1)) {
      model.selected = index;
      notifyListeners();
      return;
    }
    final from = model.selected!;
    if (!canMove(from, index)) {
      model.selected = null;
      notifyListeners();
      return;
    }
    final moving = model.board[from];
    model.board[index] = moving;
    model.board[from] = '';
    model.selected = null;
    if (piece.toLowerCase() == 'k') {
      model.finished = true;
      model.status = 'game.chess.player${model.turn}_won';
    } else {
      model.turn = 3 - model.turn;
      model.status = model.turn == 1
          ? 'game.chess.white_turn'
          : 'game.chess.black_turn';
    }
    notifyListeners();
  }

  void restart() {
    final fresh = ChessModel();
    model.board.setRange(0, 64, fresh.board);
    model.turn = 1;
    model.selected = null;
    model.status = 'game.chess.initial';
    model.finished = false;
    notifyListeners();
  }

  bool _isWhite(String piece) => piece == piece.toUpperCase();
}
