import 'package:material_ui/material_ui.dart';

import '../../controllers/ticTacToeController.dart';
import '../../core/theme/app_colors.dart';
import '../../models/i18n.dart';
import 'game_page_components.dart';

class TicTacToePage extends StatelessWidget {
  const TicTacToePage({super.key, required this.controller});

  final TicTacToeController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final model = controller.model;
      final status = switch (model.winner) {
        1 => 'game.player_won'.trWith(params: {'player': 1}),
        2 => 'game.player_won'.trWith(params: {'player': 2}),
        -1 => 'game.draw'.tr,
        _ => 'game.player_turn'.trWith(params: {'player': model.turn}),
      };

      return GamePageLayout(
        status: status,
        subtitle: 'game.tictactoe.subtitle'.tr,
        board: AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(2),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: model.cells.length,
            itemBuilder: (context, index) {
              final value = model.cells[index];
              final symbol = value == 1
                  ? 'X'
                  : value == 2
                  ? 'O'
                  : '';
              final color = value == 1
                  ? AppColors.darkOrange
                  : AppColors.darkBlue;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: model.winner == 0
                      ? () => controller.play(index)
                      : null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.gray25Color,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      symbol,
                      style: TextStyle(
                        color: color,
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        onRestart: controller.restart,
      );
    },
  );
}

Widget buildTicTacToePage(ChangeNotifier controller) =>
    TicTacToePage(controller: controller as TicTacToeController);
