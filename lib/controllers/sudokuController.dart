import 'package:flutter/foundation.dart';

import '../models/sudokuModel.dart';

class SudokuController extends ChangeNotifier {
  SudokuController() : model = SudokuModel();

  final SudokuModel model;

  void select(int index) {
    if (index < 0 || index >= 81 || model.selected == index) return;
    model.selected = index;
    notifyListeners();
  }

  bool isValid(int index, int value) {
    if (index < 0 || index >= 81 || value < 1 || value > 9) return false;
    final row = index ~/ 9;
    final col = index % 9;
    for (var i = 0; i < 9; i++) {
      if (i != col && model.cells[row * 9 + i] == value) return false;
      if (i != row && model.cells[i * 9 + col] == value) return false;
    }
    final startRow = (row ~/ 3) * 3;
    final startCol = (col ~/ 3) * 3;
    for (var r = startRow; r < startRow + 3; r++) {
      for (var c = startCol; c < startCol + 3; c++) {
        final cell = r * 9 + c;
        if (cell != index && model.cells[cell] == value) return false;
      }
    }
    return true;
  }

  bool setValue(int value) {
    final index = model.selected;
    if (index == null ||
        SudokuModel.puzzle[index] != 0 ||
        !isValid(index, value)) {
      return false;
    }
    model.cells[index] = value;
    notifyListeners();
    return true;
  }

  void clearValue() {
    final index = model.selected;
    if (index == null ||
        SudokuModel.puzzle[index] != 0 ||
        model.cells[index] == 0) {
      return;
    }
    model.cells[index] = 0;
    notifyListeners();
  }

  void restart() {
    model.cells.setRange(0, 81, SudokuModel.puzzle);
    model.selected = null;
    notifyListeners();
  }
}
