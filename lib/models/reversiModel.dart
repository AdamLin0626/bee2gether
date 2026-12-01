class ReversiModel {
  ReversiModel()
    : cells = List<int>.filled(64, 0)
        ..[27] = 2
        ..[28] = 1
        ..[35] = 1
        ..[36] = 2;

  final List<int> cells;
  int turn = 1;
  bool finished = false;
}
