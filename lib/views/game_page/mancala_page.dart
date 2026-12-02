import 'package:material_ui/material_ui.dart';

import '../../controllers/mancalaController.dart';

class MancalaPage extends StatelessWidget {
  const MancalaPage({super.key, required this.controller});

  final MancalaController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildMancalaPage(ChangeNotifier controller) => MancalaPage(
  controller: controller as MancalaController,
);
