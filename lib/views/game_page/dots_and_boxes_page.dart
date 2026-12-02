import 'package:material_ui/material_ui.dart';

import '../../controllers/dotsAndBoxesController.dart';

class DotsAndBoxesPage extends StatelessWidget {
  const DotsAndBoxesPage({super.key, required this.controller});

  final DotsAndBoxesController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildDotsAndBoxesPage(ChangeNotifier controller) => DotsAndBoxesPage(
  controller: controller as DotsAndBoxesController,
);
