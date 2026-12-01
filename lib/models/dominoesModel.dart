class DominoesModel {
  List<List<int>> hand1 = [];
  List<List<int>> hand2 = [];
  List<List<int>> boneyard = [];
  final List<List<int>> chain = [];
  int turn = 1;
  bool finished = false;

  List<List<int>> get currentHand => turn == 1 ? hand1 : hand2;
}
