import 'package:material_ui/material_ui.dart';

import '../../controllers/chessController.dart';

class ChessPage extends StatelessWidget {
  const ChessPage({super.key, required this.controller});

  final ChessController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildChessPage(ChangeNotifier controller) => ChessPage(
  controller: controller as ChessController,
);
