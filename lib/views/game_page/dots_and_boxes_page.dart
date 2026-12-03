import 'package:material_ui/material_ui.dart';

import '../../controllers/dotsAndBoxesController.dart';
import '../../core/theme/app_colors.dart';
import '../../models/i18n.dart';
import 'game_page_components.dart';

class DotsAndBoxesPage extends StatelessWidget {
  const DotsAndBoxesPage({super.key, required this.controller});

  final DotsAndBoxesController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final model = controller.model;
      final status = model.finished
          ? (model.score1 == model.score2
                ? 'game.draw'.tr
                : 'game.player_won'.trWith(
                    params: {'player': model.score1 > model.score2 ? 1 : 2},
                  ))
          : 'game.player_turn'.trWith(params: {'player': model.turn});

      return GamePageLayout(
        status: status,
        subtitle: 'game.dots_and_boxes.subtitle'.tr,
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ScoreBadge(
              label: 'game.player'.trWith(params: {'player': 1}),
              score: model.score1,
              color: AppColors.darkOrange,
            ),
            const SizedBox(width: 12),
            _ScoreBadge(
              label: 'game.player'.trWith(params: {'player': 2}),
              score: model.score2,
              color: AppColors.darkBlue,
            ),
          ],
        ),
        board: AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 49,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
            ),
            itemBuilder: (context, index) {
              final row = index ~/ 7;
              final column = index % 7;
              if (row.isEven && column.isEven) {
                return Center(
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.gray75Color,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              }

              if (row.isEven) {
                final edge = (row ~/ 2) * 3 + (column ~/ 2);
                final owner = model.horizontalEdges[edge];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: owner == 0 && !model.finished
                        ? () => controller.drawHorizontalEdge(
                            row ~/ 2,
                            column ~/ 2,
                          )
                        : null,
                    child: Center(
                      child: FractionallySizedBox(
                        widthFactor: 0.94,
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: _edgeColor(owner),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              if (column.isEven) {
                final edge = (row ~/ 2) * 4 + (column ~/ 2);
                final owner = model.verticalEdges[edge];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: owner == 0 && !model.finished
                        ? () =>
                              controller.drawVerticalEdge(row ~/ 2, column ~/ 2)
                        : null,
                    child: Center(
                      child: FractionallySizedBox(
                        heightFactor: 0.94,
                        child: Container(
                          width: 6,
                          decoration: BoxDecoration(
                            color: _edgeColor(owner),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              final box = (row ~/ 2) * 3 + (column ~/ 2);
              final owner = model.owners[box];
              return Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: owner == 1
                      ? AppColors.lightOrange
                      : owner == 2
                      ? AppColors.lightBlue
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                ),
                alignment: Alignment.center,
                child: owner == 0
                    ? null
                    : Icon(
                        owner == 1 ? Icons.close : Icons.circle_outlined,
                        size: 17,
                        color: owner == 1
                            ? AppColors.darkOrange
                            : AppColors.darkBlue,
                      ),
              );
            },
          ),
        ),
        onRestart: controller.restart,
      );
    },
  );

  static Color _edgeColor(int owner) => switch (owner) {
    1 => AppColors.darkOrange,
    2 => AppColors.darkBlue,
    _ => AppColors.gray25Color.withAlpha(145),
  };
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({
    required this.label,
    required this.score,
    required this.color,
  });

  final String label;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.transparent,
      border: Border.all(color: color, width: 1.5),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      '$label：$score',
      style: TextStyle(color: color, fontWeight: FontWeight.w700),
    ),
  );
}

Widget buildDotsAndBoxesPage(ChangeNotifier controller) =>
    DotsAndBoxesPage(controller: controller as DotsAndBoxesController);
