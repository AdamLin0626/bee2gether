class NinetyNineModel {
  int total = 0;
  int turn = 1;
  int lives1 = 3;
  int lives2 = 3;
  List<int> hand = [];
  String status = '輪到玩家 1 出牌。';

  bool get finished => lives1 == 0 || lives2 == 0;
}
