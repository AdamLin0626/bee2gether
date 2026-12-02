import 'package:material_ui/material_ui.dart';

import '../../controllers/slapjackController.dart';

class SlapjackPage extends StatelessWidget {
  const SlapjackPage({super.key, required this.controller});

  final SlapjackController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildSlapjackPage(ChangeNotifier controller) => SlapjackPage(
  controller: controller as SlapjackController,
);
