class HockeyPoint {
  const HockeyPoint(this.x, this.y);

  final double x;
  final double y;
}

class AirHockeyModel {
  HockeyPoint puck = const HockeyPoint(.5, .5);
  HockeyPoint velocity = const HockeyPoint(.006, .009);
  double bottomPaddle = .5;
  double topPaddle = .5;
  int score1 = 0;
  int score2 = 0;

  bool get finished => score1 >= 7 || score2 >= 7;
}
