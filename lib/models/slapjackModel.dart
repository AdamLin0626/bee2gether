class SlapjackModel {
  SlapjackModel() : deck = [];

  List<int> deck;
  final List<int> pile = [];
  int turn = 1;
  int score1 = 0;
  int score2 = 0;
  bool awaitSlap = false;
  String status = '翻牌，看到 J 就拍牌堆。';

  bool get finished => deck.isEmpty && !awaitSlap;
}
