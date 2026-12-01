class MemoryModel {
  MemoryModel()
    : cards = [
        '🐝',
        '🍯',
        '🌻',
        '🍓',
        '🌙',
        '💛',
        '🐝',
        '🍯',
        '🌻',
        '🍓',
        '🌙',
        '💛',
      ];

  List<String> cards;
  final Set<int> open = {};
  final Set<int> matched = {};
  int? first;
  int turn = 1;
  int score1 = 0;
  int score2 = 0;
  bool checking = false;

  bool get finished => matched.length == cards.length;
}
