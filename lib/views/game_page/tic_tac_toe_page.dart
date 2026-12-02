import 'package:material_ui/material_ui.dart';

import '../../controllers/ticTacToeController.dart';

class TicTacToePage extends StatelessWidget {
  const TicTacToePage({super.key, required this.controller});

  final TicTacToeController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildTicTacToePage(ChangeNotifier controller) => TicTacToePage(
  controller: controller as TicTacToeController,
);
