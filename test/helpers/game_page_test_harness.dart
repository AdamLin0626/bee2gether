import 'package:material_ui/material_ui.dart';

import 'package:bee2gether/controllers/gameControllerFactory.dart';
import 'package:bee2gether/models/gameCatalogModel.dart';
import 'package:bee2gether/views/game_page.dart';

/// Pumps any catalog game inside the Material environment required by its page.
class GamePageTestHarness extends StatelessWidget {
  const GamePageTestHarness({super.key, required this.gameId});

  final String gameId;

  @override
  Widget build(BuildContext context) {
    final game = gameInfoFor(gameId);
    if (game == null) {
      throw ArgumentError.value(gameId, 'gameId', 'Unknown game id');
    }

    return MaterialApp(
      home: GameHostPage(game: game, controller: createGameController(gameId)),
    );
  }
}
