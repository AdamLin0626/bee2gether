class DotsAndBoxesModel {
  DotsAndBoxesModel()
    : lines = List<int>.filled(9, 0),
      owners = List<int>.filled(9, 0);

  final List<int> lines;
  final List<int> owners;
  int turn = 1;
  int score1 = 0;
  int score2 = 0;

  bool get finished => owners.every((owner) => owner != 0);
}
