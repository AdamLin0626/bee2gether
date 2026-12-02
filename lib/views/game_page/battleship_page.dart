import 'package:material_ui/material_ui.dart';

import '../../controllers/battleshipController.dart';

class BattleshipPage extends StatelessWidget {
  const BattleshipPage({super.key, required this.controller});

  final BattleshipController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildBattleshipPage(ChangeNotifier controller) => BattleshipPage(
  controller: controller as BattleshipController,
);
