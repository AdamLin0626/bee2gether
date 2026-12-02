import 'package:material_ui/material_ui.dart';

import '../../controllers/connectFourController.dart';

class ConnectFourPage extends StatelessWidget {
  const ConnectFourPage({super.key, required this.controller});

  final ConnectFourController controller;

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Widget buildConnectFourPage(ChangeNotifier controller) => ConnectFourPage(
  controller: controller as ConnectFourController,
);
