import 'package:material_ui/material_ui.dart';

import '../../controllers/dominoesController.dart';

class DominoesPage extends StatelessWidget {
  const DominoesPage({super.key, required this.controller});

  final DominoesController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildDominoesPage(ChangeNotifier controller) => DominoesPage(
  controller: controller as DominoesController,
);
