import 'package:material_ui/material_ui.dart';

import '../../controllers/guessWhoController.dart';

class GuessWhoPage extends StatelessWidget {
  const GuessWhoPage({super.key, required this.controller});

  final GuessWhoController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildGuessWhoPage(ChangeNotifier controller) => GuessWhoPage(
  controller: controller as GuessWhoController,
);
