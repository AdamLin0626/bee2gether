import 'package:flutter_test/flutter_test.dart';

import 'package:bee2gether/controllers/chessController.dart';
import 'package:bee2gether/controllers/connectFourController.dart';
import 'package:bee2gether/controllers/dotsAndBoxesController.dart';
import 'package:bee2gether/controllers/ticTacToeController.dart';

void main() {
  group('Tic-tac-toe', () {
    test('detects a winner, blocks later moves, and restarts', () {
      final game = TicTacToeController();
      game.play(0);
      game.play(3);
      game.play(1);
      game.play(4);
      game.play(2);

      expect(game.model.winner, 1);
      expect(game.model.cells[5], 0);
      game.restart();
      expect(game.model.winner, 0);
      expect(game.model.cells.every((cell) => cell == 0), isTrue);
    });
  });

  group('Dots and boxes', () {
    test('claims a completed box and lets its owner play again', () {
      final game = DotsAndBoxesController();
      game.drawHorizontalEdge(0, 0);
      game.drawHorizontalEdge(1, 0);
      game.drawVerticalEdge(0, 0);
      game.drawVerticalEdge(0, 1);

      expect(game.model.owners[0], 2);
      expect(game.model.score2, 1);
      expect(game.model.turn, 2);
      game.restart();
      expect(game.model.horizontalEdges.every((edge) => edge == 0), isTrue);
      expect(game.model.verticalEdges.every((edge) => edge == 0), isTrue);
      expect(game.model.owners.every((owner) => owner == 0), isTrue);
    });
  });

  group('Connect four', () {
    test('detects four consecutive pieces and restarts', () {
      final game = ConnectFourController();
      for (final column in [0, 0, 1, 1, 2, 2, 3]) {
        game.drop(column);
      }

      expect(game.model.winner, 1);
      game.restart();
      expect(game.model.winner, 0);
      expect(game.model.cells.every((cell) => cell == 0), isTrue);
    });
  });

  group('Chess', () {
    test('supports a double pawn move and reports its en passant target', () {
      final game = ChessController();
      expect(game.canMove(52, 36), isTrue);
      expect(game.canMove(52, 28), isFalse);
      game.selectOrMove(52);
      game.selectOrMove(36);

      expect(game.model.board[36], 'P');
      expect(game.model.enPassantTarget, 44);
      expect(game.model.turn, 2);
    });

    test('does not allow a move that exposes its own king', () {
      final game = ChessController();
      game.model.board.fillRange(0, 64, '');
      game.model.board[60] = 'K';
      game.model.board[0] = 'k';
      game.model.board[4] = 'r';
      game.model.board[52] = 'R';

      expect(game.canMove(52, 48), isFalse);
      expect(game.canMove(52, 44), isTrue);
    });

    test('castles and moves the rook', () {
      final game = ChessController();
      game.model.board.fillRange(0, 64, '');
      game.model.board[60] = 'K';
      game.model.board[63] = 'R';
      game.model.board[4] = 'k';

      expect(game.canMove(60, 62), isTrue);
      game.selectOrMove(60);
      game.selectOrMove(62);
      expect(game.model.board[62], 'K');
      expect(game.model.board[61], 'R');
      expect(game.model.whiteKingSideCastle, isFalse);
    });

    test('cannot castle through an attacked square', () {
      final game = ChessController();
      game.model.board.fillRange(0, 64, '');
      game.model.board[60] = 'K';
      game.model.board[63] = 'R';
      game.model.board[0] = 'k';
      game.model.board[5] = 'r';

      expect(game.canMove(60, 62), isFalse);
    });

    test('supports en passant and removes the captured pawn', () {
      final game = ChessController();
      game.model.board.fillRange(0, 64, '');
      game.model.board[60] = 'K';
      game.model.board[4] = 'k';
      game.model.board[27] = 'P';
      game.model.board[28] = 'p';
      game.model.turn = 1;
      game.model.enPassantTarget = 20;

      expect(game.canMove(27, 20), isTrue);
      game.selectOrMove(27);
      game.selectOrMove(20);
      expect(game.model.board[20], 'P');
      expect(game.model.board[28], isEmpty);
    });

    test('promotes a pawn to a queen', () {
      final game = ChessController();
      game.model.board.fillRange(0, 64, '');
      game.model.board[60] = 'K';
      game.model.board[7] = 'k';
      game.model.board[8] = 'P';

      expect(game.canMove(8, 0), isTrue);
      game.selectOrMove(8);
      game.selectOrMove(0);

      expect(game.model.board[0], 'Q');
      expect(game.model.turn, 2);
    });

    test('recognizes checkmate', () {
      final game = ChessController();
      for (final move in [
        (53, 45), // f2-f3
        (12, 28), // e7-e5
        (54, 38), // g2-g4
        (3, 39), // Qd8-h4#
      ]) {
        game.selectOrMove(move.$1);
        game.selectOrMove(move.$2);
      }

      expect(game.model.finished, isTrue);
      expect(game.model.status, contains('將死'));
      expect(game.model.isCurrentPlayerInCheck, isTrue);
    });
  });
}
