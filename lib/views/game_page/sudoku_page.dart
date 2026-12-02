import 'package:material_ui/material_ui.dart';

import '../../controllers/sudokuController.dart';

class SudokuPage extends StatelessWidget {
  const SudokuPage({super.key, required this.controller});

  final SudokuController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildSudokuPage(ChangeNotifier controller) => SudokuPage(
  controller: controller as SudokuController,
);
