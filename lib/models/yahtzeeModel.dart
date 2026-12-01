class YahtzeeModel {
  YahtzeeModel()
    : dice = List<int>.filled(5, 1),
      used = [<String>{}, <String>{}],
      scores = [0, 0];

  List<int> dice;
  final Set<int> held = {};
  final List<Set<String>> used;
  final List<int> scores;
  int turn = 0;
  int rollsLeft = 3;
}
