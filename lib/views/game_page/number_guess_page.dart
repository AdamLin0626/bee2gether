import 'package:material_ui/material_ui.dart';

import '../../controllers/numberGuessController.dart';

class NumberGuessPage extends StatelessWidget {
  const NumberGuessPage({super.key, required this.controller});

  final NumberGuessController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildNumberGuessPage(ChangeNotifier controller) => NumberGuessPage(
  controller: controller as NumberGuessController,
);
