import 'package:material_ui/material_ui.dart';

import '../../controllers/ninetyNineController.dart';

class NinetyNinePage extends StatelessWidget {
  const NinetyNinePage({super.key, required this.controller});

  final NinetyNineController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildNinetyNinePage(ChangeNotifier controller) => NinetyNinePage(
  controller: controller as NinetyNineController,
);
