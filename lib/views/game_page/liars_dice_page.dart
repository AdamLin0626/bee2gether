import 'package:material_ui/material_ui.dart';

import '../../controllers/liarsDiceController.dart';

class LiarsDicePage extends StatelessWidget {
  const LiarsDicePage({super.key, required this.controller});

  final LiarsDiceController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildLiarsDicePage(ChangeNotifier controller) => LiarsDicePage(
  controller: controller as LiarsDiceController,
);
