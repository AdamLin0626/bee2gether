import 'package:flutter/foundation.dart';

import 'airHockeyController.dart';
import 'battleshipController.dart';
import 'blackjackController.dart';
import 'chessController.dart';
import 'connectFourController.dart';
import 'dotsAndBoxesController.dart';
import 'dominoesController.dart';
import 'guessWhoController.dart';
import 'liarsDiceController.dart';
import 'mancalaController.dart';
import 'memoryController.dart';
import 'ninetyNineController.dart';
import 'numberGuessController.dart';
import 'reversiController.dart';
import 'slapjackController.dart';
import 'sudokuController.dart';
import 'ticTacToeController.dart';
import 'yahtzeeController.dart';

ChangeNotifier createGameController(String gameId) => switch (gameId) {
  '1a2b' => NumberGuessController(),
  'tictactoe' => TicTacToeController(),
  'dotsandboxes' => DotsAndBoxesController(),
  'yahtzee' => YahtzeeController(),
  'chess' => ChessController(),
  'battleship' => BattleshipController(),
  'airhockey' => AirHockeyController(),
  'connectfour' => ConnectFourController(),
  'reversi' => ReversiController(),
  'memory' => MemoryController(),
  'sudoku' => SudokuController(),
  'mancala' => MancalaController(),
  'slapjack' => SlapjackController(),
  'blackjack' => BlackjackController(),
  'liarsdice' => LiarsDiceController(),
  'ninetynine' => NinetyNineController(),
  'guesswho' => GuessWhoController(),
  'dominoes' => DominoesController(),
  _ => throw ArgumentError.value(gameId, 'gameId', 'Unknown game id'),
};
