import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/airHockeyModel.dart';

class AirHockeyController extends ChangeNotifier {
  AirHockeyController({bool autoStart = false}) : model = AirHockeyModel() {
    if (autoStart) start();
  }

  final AirHockeyModel model;
  Timer? _timer;

  void start() {
    if (_timer != null || model.finished) return;
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) => tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void setBottomPaddle(double x) {
    model.bottomPaddle = x.clamp(0, 1).toDouble();
    notifyListeners();
  }

  void tick() {
    if (model.finished) {
      stop();
      return;
    }
    model.topPaddle += (model.puck.x - model.topPaddle)
        .clamp(-.008, .008)
        .toDouble();
    var x = model.puck.x + model.velocity.x;
    var y = model.puck.y + model.velocity.y;
    var vx = model.velocity.x;
    var vy = model.velocity.y;
    if (x < .06 || x > .94) vx = -vx;
    x = x.clamp(.06, .94).toDouble();
    if (vy < 0 && y < .14 && (x - model.topPaddle).abs() < .18) {
      vy = vy.abs();
      vx += (x - model.topPaddle) * .02;
    } else if (vy > 0 && y > .86 && (x - model.bottomPaddle).abs() < .18) {
      vy = -vy.abs();
      vx += (x - model.bottomPaddle) * .02;
    } else if (y < .02) {
      model.score1++;
      _resetPuck();
    } else if (y > .98) {
      model.score2++;
      _resetPuck();
    }
    if (y >= .02 && y <= .98) {
      model.puck = HockeyPoint(x, y);
      model.velocity = HockeyPoint(
        vx.clamp(-.018, .018).toDouble(),
        vy.clamp(-.018, .018).toDouble(),
      );
    }
    if (model.finished) stop();
    notifyListeners();
  }

  void restart() {
    model.score1 = 0;
    model.score2 = 0;
    model.bottomPaddle = .5;
    model.topPaddle = .5;
    _resetPuck();
    start();
    notifyListeners();
  }

  void _resetPuck() {
    model.puck = const HockeyPoint(.5, .5);
    model.velocity = HockeyPoint(
      (model.score1 + model.score2).isEven ? .006 : -.006,
      .009,
    );
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
