import 'package:material_ui/material_ui.dart';

import '../../controllers/yahtzeeController.dart';

class YahtzeePage extends StatelessWidget {
  const YahtzeePage({super.key, required this.controller});

  final YahtzeeController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildYahtzeePage(ChangeNotifier controller) => YahtzeePage(
  controller: controller as YahtzeeController,
);
