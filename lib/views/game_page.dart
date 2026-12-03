import 'package:material_ui/material_ui.dart';

import '../core/theme/app_toolbar.dart';
import '../models/gameCatalogModel.dart';
import '../controllers/gameControllerFactory.dart';
import 'game_page/tic_tac_toe_page.dart';
import 'game_page/dots_and_boxes_page.dart';
import 'game_page/chess_page.dart';
import 'game_page/connect_four_page.dart';

/// Opens the selected game's page and keeps the app toolbar available.
Future<void> newPage(
  BuildContext context,
  String gameId, {
  required ValueChanged<int> onToolbarSelected,
}) async {
  final game = gameInfoFor(gameId);
  if (game == null) return;
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => GameHostPage(
        game: game,
        controller: createGameController(gameId),
        onToolbarSelected: onToolbarSelected,
      ),
    ),
  );
}

class GameHostPage extends StatefulWidget {
  const GameHostPage({
    super.key,
    required this.game,
    required this.controller,
    required this.onToolbarSelected,
  });

  final GameInfo game;
  final ChangeNotifier controller;
  final ValueChanged<int> onToolbarSelected;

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
    backgroundColor: Colors.transparent,
    appBar: AppBar(
      title: Text(widget.game.title),
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    body: _buildGamePage(),
    bottomNavigationBar: AppToolbar(
      currentIndex: 3,
      onSelected: (index) {
        Navigator.of(context).pop();
        widget.onToolbarSelected(index);
      },
    ),
  );

  Widget _buildGamePage() => switch (widget.game.id) {
    'tictactoe' => buildTicTacToePage(widget.controller),
    'dotsandboxes' => buildDotsAndBoxesPage(widget.controller),
    'chess' => buildChessPage(widget.controller),
    'connectfour' => buildConnectFourPage(widget.controller),
    _ => const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('此遊戲介面尚未完成，目前可玩 OOXX、點格棋、西洋棋與四子棋。'),
      ),
    ),
  };
}
