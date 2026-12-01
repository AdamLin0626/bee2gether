class BattleshipModel {
  BattleshipModel()
    : enemyShips = {1, 2, 3, 18, 26, 34, 52, 53},
      playerShips = {8, 9, 10, 24, 32, 40, 55, 56};

  final Set<int> enemyShips;
  final Set<int> playerShips;
  final Set<int> shots = {};
  final Set<int> enemyShots = {};
  int hitCount = 0;
  int lostCount = 0;
  String status = '點擊敵方海域發射。';
  bool finished = false;
}
