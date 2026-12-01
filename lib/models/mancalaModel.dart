class MancalaModel {
  MancalaModel()
    : pits = List<int>.filled(14, 4)
        ..[6] = 0
        ..[13] = 0;

  final List<int> pits;
  int turn = 1;
  bool finished = false;
}
