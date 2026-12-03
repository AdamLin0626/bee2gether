import 'package:material_ui/material_ui.dart';

import 'i18n.dart';

class GameInfo {
  const GameInfo({required this.id, required this.icon});

  final String id;
  final IconData icon;

  String get title => 'game.catalog.$id.title'.tr;
  String get description => 'game.catalog.$id.description'.tr;
}

const gameCatalog = <GameInfo>[
  GameInfo(id: '1a2b', icon: Icons.pin_outlined),
  GameInfo(id: 'tictactoe', icon: Icons.grid_3x3),
  GameInfo(id: 'dotsandboxes', icon: Icons.border_all),
  GameInfo(id: 'yahtzee', icon: Icons.casino_outlined),
  GameInfo(id: 'chess', icon: Icons.grid_on),
  GameInfo(id: 'battleship', icon: Icons.directions_boat_outlined),
  GameInfo(id: 'airhockey', icon: Icons.sports_hockey),
  GameInfo(id: 'connectfour', icon: Icons.circle_outlined),
  GameInfo(id: 'reversi', icon: Icons.album_outlined),
  GameInfo(id: 'memory', icon: Icons.style_outlined),
  GameInfo(id: 'sudoku', icon: Icons.calculate_outlined),
  GameInfo(id: 'mancala', icon: Icons.circle_outlined),
  GameInfo(id: 'slapjack', icon: Icons.pan_tool_alt_outlined),
  GameInfo(id: 'blackjack', icon: Icons.style_outlined),
  GameInfo(id: 'liarsdice', icon: Icons.casino),
  GameInfo(id: 'ninetynine', icon: Icons.filter_9_plus),
  GameInfo(id: 'guesswho', icon: Icons.face_retouching_natural),
  GameInfo(id: 'dominoes', icon: Icons.view_week_outlined),
];

GameInfo? gameInfoFor(String id) {
  for (final game in gameCatalog) {
    if (game.id == id) return game;
  }
  return null;
}
