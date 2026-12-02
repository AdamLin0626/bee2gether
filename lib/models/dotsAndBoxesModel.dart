class DotsAndBoxesModel {
  DotsAndBoxesModel()
    : horizontalEdges = List<int>.filled(12, 0),
      verticalEdges = List<int>.filled(12, 0),
      owners = List<int>.filled(9, 0);

  /// Four rows of three horizontal edges.
  final List<int> horizontalEdges;

  /// Three rows of four vertical edges.
  final List<int> verticalEdges;

  /// The owner of each box in the 3 by 3 grid.
  final List<int> owners;
  int turn = 1;
  int score1 = 0;
  int score2 = 0;

  bool get finished => owners.every((owner) => owner != 0);
}
