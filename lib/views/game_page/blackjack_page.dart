import 'package:material_ui/material_ui.dart';

import '../../controllers/blackjackController.dart';

class BlackjackPage extends StatelessWidget {
  const BlackjackPage({super.key, required this.controller});

  final BlackjackController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildBlackjackPage(ChangeNotifier controller) => BlackjackPage(
  controller: controller as BlackjackController,
);
