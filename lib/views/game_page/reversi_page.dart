import 'package:material_ui/material_ui.dart';

import '../../controllers/reversiController.dart';

class ReversiPage extends StatelessWidget {
  const ReversiPage({super.key, required this.controller});

  final ReversiController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildReversiPage(ChangeNotifier controller) => ReversiPage(
  controller: controller as ReversiController,
);
