import 'package:material_ui/material_ui.dart';

import '../models/gameCatalogModel.dart';
import '../controllers/gameControllerFactory.dart';
import 'game_page/number_guess_page.dart';
import 'game_page/tic_tac_toe_page.dart';
import 'game_page/dots_and_boxes_page.dart';
import 'game_page/yahtzee_page.dart';
import 'game_page/chess_page.dart';
import 'game_page/battleship_page.dart';
import 'game_page/air_hockey_page.dart';
import 'game_page/connect_four_page.dart';
import 'game_page/reversi_page.dart';
import 'game_page/memory_page.dart';
import 'game_page/sudoku_page.dart';
import 'game_page/mancala_page.dart';
import 'game_page/slapjack_page.dart';
import 'game_page/blackjack_page.dart';
import 'game_page/liars_dice_page.dart';
import 'game_page/ninety_nine_page.dart';
import 'game_page/guess_who_page.dart';
import 'game_page/dominoes_page.dart';

/// Opens a blank game host with the selected game's controller attached.
/// Add the game's UI to [GameHostPage] when its design is ready.
Future<void> newPage(BuildContext context, String gameId) async {
  final game = gameInfoFor(gameId);
  if (game == null) return;
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) =>
          GameHostPage(game: game, controller: createGameController(gameId)),
    ),
  );
}

class GameHostPage extends StatefulWidget {
  const GameHostPage({super.key, required this.game, required this.controller});

  final GameInfo game;
  final ChangeNotifier controller;

  @override
  State<GameHostPage> createState() => _GameHostPageState();
}

class _GameHostPageState extends State<GameHostPage> {
  @override
  void dispose() {
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.game.title)),
    body: _buildGamePage(),
  );

  Widget _buildGamePage() => switch (widget.game.id) {
    '1a2b' => buildNumberGuessPage(widget.controller),
    'tictactoe' => buildTicTacToePage(widget.controller),
    'dotsandboxes' => buildDotsAndBoxesPage(widget.controller),
    'yahtzee' => buildYahtzeePage(widget.controller),
    'chess' => buildChessPage(widget.controller),
    'battleship' => buildBattleshipPage(widget.controller),
    'airhockey' => buildAirHockeyPage(widget.controller),
    'connectfour' => buildConnectFourPage(widget.controller),
    'reversi' => buildReversiPage(widget.controller),
    'memory' => buildMemoryPage(widget.controller),
    'sudoku' => buildSudokuPage(widget.controller),
    'mancala' => buildMancalaPage(widget.controller),
    'slapjack' => buildSlapjackPage(widget.controller),
    'blackjack' => buildBlackjackPage(widget.controller),
    'liarsdice' => buildLiarsDicePage(widget.controller),
    'ninetynine' => buildNinetyNinePage(widget.controller),
    'guesswho' => buildGuessWhoPage(widget.controller),
    'dominoes' => buildDominoesPage(widget.controller),
    _ => throw ArgumentError.value(
      widget.game.id,
      'gameId',
      'No game page registered',
    ),
  };
}
