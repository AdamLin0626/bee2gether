class NumberGuessEntry {
  const NumberGuessEntry({required this.guess, required this.result});

  final String guess;
  final String result;
}

class NumberGuessModel {
  NumberGuessModel({required this.secret});

  String secret;
  String input = '';
  final List<NumberGuessEntry> history = [];
  bool finished = false;
}
