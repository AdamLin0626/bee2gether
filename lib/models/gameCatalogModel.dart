import 'package:material_ui/material_ui.dart';

class GameInfo {
  const GameInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
}

const gameCatalog = <GameInfo>[
  GameInfo(
    id: '1a2b',
    title: '1A2B 猜數字',
    description: '猜出不重複的四位數字。',
    icon: Icons.pin_outlined,
  ),
  GameInfo(
    id: 'tictactoe',
    title: '圈叉棋',
    description: '先連成一線的玩家獲勝。',
    icon: Icons.grid_3x3,
  ),
  GameInfo(
    id: 'dotsandboxes',
    title: '點格棋',
    description: '連線完成方格，取得分數。',
    icon: Icons.border_all,
  ),
  GameInfo(
    id: 'yahtzee',
    title: '快艇骰子',
    description: '擲骰並選擇計分項目。',
    icon: Icons.casino_outlined,
  ),
  GameInfo(
    id: 'chess',
    title: '西洋棋',
    description: '輪流移動棋子，將死對手。',
    icon: Icons.grid_on,
  ),
  GameInfo(
    id: 'battleship',
    title: '海戰棋',
    description: '找出對手藏起來的船艦。',
    icon: Icons.directions_boat_outlined,
  ),
  GameInfo(
    id: 'airhockey',
    title: '空氣曲棍球',
    description: '推動冰球，搶先得分。',
    icon: Icons.sports_hockey,
  ),
  GameInfo(
    id: 'connectfour',
    title: '四子棋',
    description: '先連成四子的玩家獲勝。',
    icon: Icons.circle_outlined,
  ),
  GameInfo(
    id: 'reversi',
    title: '黑白棋',
    description: '翻轉棋子，佔領更多格子。',
    icon: Icons.album_outlined,
  ),
  GameInfo(
    id: 'memory',
    title: '記憶配對',
    description: '翻牌找出相同的圖案。',
    icon: Icons.style_outlined,
  ),
  GameInfo(
    id: 'sudoku',
    title: '數獨',
    description: '每列、每欄和每個宮格填入 1 到 9。',
    icon: Icons.calculate_outlined,
  ),
  GameInfo(
    id: 'mancala',
    title: '播棋',
    description: '播下棋子，收集更多石子。',
    icon: Icons.circle_outlined,
  ),
  GameInfo(
    id: 'slapjack',
    title: '翻牌搶 Jack',
    description: '看到 J 時，搶先拍下牌堆。',
    icon: Icons.pan_tool_alt_outlined,
  ),
  GameInfo(
    id: 'blackjack',
    title: '21 點',
    description: '接近 21 點，但不要超過。',
    icon: Icons.style_outlined,
  ),
  GameInfo(
    id: 'liarsdice',
    title: '吹牛骰',
    description: '猜測桌上骰子的數量，或挑戰對手。',
    icon: Icons.casino,
  ),
  GameInfo(
    id: 'ninetynine',
    title: '99 點',
    description: '出牌後讓總點數維持在 99 以下。',
    icon: Icons.filter_9_plus,
  ),
  GameInfo(
    id: 'guesswho',
    title: '猜猜我是誰',
    description: '用是非題找出隱藏角色。',
    icon: Icons.face_retouching_natural,
  ),
  GameInfo(
    id: 'dominoes',
    title: '骨牌',
    description: '接上相同點數的骨牌。',
    icon: Icons.view_week_outlined,
  ),
];

GameInfo? gameInfoFor(String id) {
  for (final game in gameCatalog) {
    if (game.id == id) return game;
  }
  return null;
}
