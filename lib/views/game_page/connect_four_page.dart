import 'package:material_ui/material_ui.dart';

import '../../controllers/connectFourController.dart';
import '../../core/theme/app_colors.dart';
import 'game_page_components.dart';

class ConnectFourPage extends StatelessWidget {
  const ConnectFourPage({super.key, required this.controller});

  final ConnectFourController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final model = controller.model;
      final status = switch (model.winner) {
        1 => '玩家 1 獲勝',
        2 => '玩家 2 獲勝',
        -1 => '平手',
        _ => '玩家 ${model.turn} 的回合',
      };

      return GamePageLayout(
        status: status,
        subtitle: '先將四枚棋子連成一線即可獲勝',
        footer: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PlayerLegend(label: '玩家 1', color: AppColors.darkOrange),
            SizedBox(width: 18),
            _PlayerLegend(label: '玩家 2', color: AppColors.darkBlue),
          ],
        ),
        board: AspectRatio(
          aspectRatio: 7 / 6,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: model.cells.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemBuilder: (context, index) {
              final value = model.cells[index];
              final color = value == 1
                  ? AppColors.darkOrange
                  : value == 2
                  ? AppColors.darkBlue
                  : Colors.transparent;
              final column = index % 7;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: model.winner == 0
                      ? () => controller.drop(column)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: value == 0
                            ? Border.all(
                                color: AppColors.gray25Color,
                                width: 1.2,
                              )
                            : null,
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

class _PlayerLegend extends StatelessWidget {
  const _PlayerLegend({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 13,
        height: 13,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label),
    ],
  );
}

Widget buildConnectFourPage(ChangeNotifier controller) =>
    ConnectFourPage(controller: controller as ConnectFourController);
