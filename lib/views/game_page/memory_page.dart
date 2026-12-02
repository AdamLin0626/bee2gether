import 'package:material_ui/material_ui.dart';

import '../../controllers/memoryController.dart';

class MemoryPage extends StatelessWidget {
  const MemoryPage({super.key, required this.controller});

  final MemoryController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildMemoryPage(ChangeNotifier controller) => MemoryPage(
  controller: controller as MemoryController,
);
