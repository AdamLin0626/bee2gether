import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';

import '../models/gameCatalogModel.dart';
import '../controllers/gameControllerFactory.dart';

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
    body: const SizedBox.expand(),
  );
}
