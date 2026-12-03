import 'package:flutter/foundation.dart';

import '../controllers/chessController.dart';
import '../controllers/connectFourController.dart';
import '../controllers/dotsAndBoxesController.dart';
import '../controllers/ticTacToeController.dart';
import 'room_connection_service.dart';

class OnlineGameBridge extends ChangeNotifier {
  OnlineGameBridge({required this.controller, required this.match})
    : _adapter = _GameStateAdapter(match.gameType, controller);

  final ChangeNotifier controller;
  final OnlineGameMatch match;
  final _GameStateAdapter _adapter;
  final RoomConnectionService _connection = RoomConnectionService.instance;

  int _revision = -1;
  bool _applyingRemoteState = false;
  bool _started = false;

  bool get isHost => match.hostId == _connection.playerId;
  bool get isFinished => _adapter.isFinished;
  bool get isMyTurn => _adapter.turn == (isHost ? 1 : 2);
  bool get canInteract =>
      _connection.isPartnerOnline &&
      _connection.isMatchAccepted(match.matchId) &&
      (isFinished || isMyTurn);

  void start() {
    if (_started) return;
    _started = true;
    controller.addListener(_publishLocalState);
    _connection.addListener(_handleConnectionChange);
    _connection.addGameListener(match.matchId, _receiveRemoteState);

    if (isHost && _revision < 0) {
      _revision = 0;
      _connection.publishGameState(
        matchId: match.matchId,
        revision: _revision,
        state: _adapter.snapshot(),
      );
    }
    notifyListeners();
  }

  void _handleConnectionChange() {
    if (_started) notifyListeners();
  }

  void _publishLocalState() {
    if (!_started || _applyingRemoteState) return;
    _revision++;
    _connection.publishGameState(
      matchId: match.matchId,
      revision: _revision,
      state: _adapter.snapshot(),
    );
    notifyListeners();
  }

  void _receiveRemoteState(OnlineGameState incoming) {
    if (!_started ||
        incoming.matchId != match.matchId ||
        incoming.gameType != match.gameType ||
        incoming.revision <= _revision) {
      return;
    }

    _applyingRemoteState = true;
    final applied = _adapter.apply(incoming.state);
    _applyingRemoteState = false;
    if (!applied) return;

    _revision = incoming.revision;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_started) {
      _started = false;
      controller.removeListener(_publishLocalState);
      _connection.removeListener(_handleConnectionChange);
      _connection.removeGameListener(match.matchId);
      _connection.endOnlineGame(match.matchId);
    }
    super.dispose();
  }
}

class _GameStateAdapter {
  _GameStateAdapter(this.gameType, this.controller);

  final String gameType;
  final ChangeNotifier controller;

  int get turn => switch (gameType) {
    'tictactoe' => (controller as TicTacToeController).model.turn,
    'dotsandboxes' => (controller as DotsAndBoxesController).model.turn,
    'chess' => (controller as ChessController).model.turn,
    'connectfour' => (controller as ConnectFourController).model.turn,
    _ => 0,
  };

  bool get isFinished => switch (gameType) {
    'tictactoe' =>
      (controller as TicTacToeController).model.winner != 0,
    'dotsandboxes' => (controller as DotsAndBoxesController).model.finished,
    'chess' => (controller as ChessController).model.finished,
    'connectfour' => (controller as ConnectFourController).model.winner != 0,
    _ => true,
  };

  Map<String, dynamic> snapshot() => switch (gameType) {
    'tictactoe' => _ticTacToeSnapshot(),
    'dotsandboxes' => _dotsAndBoxesSnapshot(),
    'chess' => _chessSnapshot(),
    'connectfour' => _connectFourSnapshot(),
    _ => throw ArgumentError.value(gameType, 'gameType'),
  };

  bool apply(Map<String, dynamic> state) => switch (gameType) {
    'tictactoe' => _applyTicTacToe(state),
    'dotsandboxes' => _applyDotsAndBoxes(state),
    'chess' => _applyChess(state),
    'connectfour' => _applyConnectFour(state),
    _ => false,
  };

  Map<String, dynamic> _ticTacToeSnapshot() {
    final model = (controller as TicTacToeController).model;
    return {
      'cells': model.cells,
      'turn': model.turn,
      'winner': model.winner,
    };
  }

  bool _applyTicTacToe(Map<String, dynamic> state) {
    final model = (controller as TicTacToeController).model;
    final cells = _intList(state['cells'], model.cells.length);
    final turn = _int(state['turn']);
    final winner = _int(state['winner']);
    if (cells == null || turn == null || winner == null) return false;
    model.cells.setAll(0, cells);
    model.turn = turn;
    model.winner = winner;
    controller.notifyListeners();
    return true;
  }

  Map<String, dynamic> _dotsAndBoxesSnapshot() {
    final model = (controller as DotsAndBoxesController).model;
    return {
      'horizontalEdges': model.horizontalEdges,
      'verticalEdges': model.verticalEdges,
      'owners': model.owners,
      'turn': model.turn,
      'score1': model.score1,
      'score2': model.score2,
    };
  }

  bool _applyDotsAndBoxes(Map<String, dynamic> state) {
    final model = (controller as DotsAndBoxesController).model;
    final horizontalEdges = _intList(
      state['horizontalEdges'],
      model.horizontalEdges.length,
    );
    final verticalEdges = _intList(
      state['verticalEdges'],
      model.verticalEdges.length,
    );
    final owners = _intList(state['owners'], model.owners.length);
    final turn = _int(state['turn']);
    final score1 = _int(state['score1']);
    final score2 = _int(state['score2']);
    if (horizontalEdges == null ||
        verticalEdges == null ||
        owners == null ||
        turn == null ||
        score1 == null ||
        score2 == null) {
      return false;
    }
    model.horizontalEdges.setAll(0, horizontalEdges);
    model.verticalEdges.setAll(0, verticalEdges);
    model.owners.setAll(0, owners);
    model.turn = turn;
    model.score1 = score1;
    model.score2 = score2;
    controller.notifyListeners();
    return true;
  }

  Map<String, dynamic> _chessSnapshot() {
    final model = (controller as ChessController).model;
    return {
      'board': model.board,
      'turn': model.turn,
      'selected': model.selected,
      'enPassantTarget': model.enPassantTarget,
      'whiteKingSideCastle': model.whiteKingSideCastle,
      'whiteQueenSideCastle': model.whiteQueenSideCastle,
      'blackKingSideCastle': model.blackKingSideCastle,
      'blackQueenSideCastle': model.blackQueenSideCastle,
      'status': model.status,
      'finished': model.finished,
      'isCurrentPlayerInCheck': model.isCurrentPlayerInCheck,
    };
  }

  bool _applyChess(Map<String, dynamic> state) {
    final model = (controller as ChessController).model;
    final board = _stringList(state['board'], model.board.length);
    final turn = _int(state['turn']);
    final selected = _optionalInt(state['selected']);
    final enPassantTarget = _optionalInt(state['enPassantTarget']);
    final whiteKingSideCastle = state['whiteKingSideCastle'];
    final whiteQueenSideCastle = state['whiteQueenSideCastle'];
    final blackKingSideCastle = state['blackKingSideCastle'];
    final blackQueenSideCastle = state['blackQueenSideCastle'];
    final status = state['status'];
    final finished = state['finished'];
    final isCurrentPlayerInCheck = state['isCurrentPlayerInCheck'];
    if (board == null ||
        turn == null ||
        whiteKingSideCastle is! bool ||
        whiteQueenSideCastle is! bool ||
        blackKingSideCastle is! bool ||
        blackQueenSideCastle is! bool ||
        status is! String ||
        finished is! bool ||
        isCurrentPlayerInCheck is! bool) {
      return false;
    }
    model.board.setRange(0, model.board.length, board);
    model.turn = turn;
    model.selected = selected;
    model.enPassantTarget = enPassantTarget;
    model.whiteKingSideCastle = whiteKingSideCastle;
    model.whiteQueenSideCastle = whiteQueenSideCastle;
    model.blackKingSideCastle = blackKingSideCastle;
    model.blackQueenSideCastle = blackQueenSideCastle;
    model.status = status;
    model.finished = finished;
    model.isCurrentPlayerInCheck = isCurrentPlayerInCheck;
    controller.notifyListeners();
    return true;
  }

  Map<String, dynamic> _connectFourSnapshot() {
    final model = (controller as ConnectFourController).model;
    return {
      'cells': model.cells,
      'turn': model.turn,
      'winner': model.winner,
    };
  }

  bool _applyConnectFour(Map<String, dynamic> state) {
    final model = (controller as ConnectFourController).model;
    final cells = _intList(state['cells'], model.cells.length);
    final turn = _int(state['turn']);
    final winner = _int(state['winner']);
    if (cells == null || turn == null || winner == null) return false;
    model.cells.setAll(0, cells);
    model.turn = turn;
    model.winner = winner;
    controller.notifyListeners();
    return true;
  }

  static int? _int(Object? value) =>
      value is num ? value.toInt() : null;

  static int? _optionalInt(Object? value) =>
      value == null ? null : _int(value);

  static List<int>? _intList(Object? value, int expectedLength) {
    if (value is! List || value.length != expectedLength) return null;
    if (value.any((item) => item is! num)) return null;
    return value.map((item) => (item as num).toInt()).toList();
  }

  static List<String>? _stringList(Object? value, int expectedLength) {
    if (value is! List || value.length != expectedLength) return null;
    if (value.any((item) => item is! String)) return null;
    return value.cast<String>();
  }
}
