import 'package:material_ui/material_ui.dart';

import '../../controllers/airHockeyController.dart';

class AirHockeyPage extends StatelessWidget {
  const AirHockeyPage({super.key, required this.controller});

  final AirHockeyController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildAirHockeyPage(ChangeNotifier controller) => AirHockeyPage(
  controller: controller as AirHockeyController,
);
