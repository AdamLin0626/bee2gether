import 'package:material_ui/material_ui.dart';

import '../../controllers/chessController.dart';
import '../../core/theme/app_colors.dart';
import '../../models/i18n.dart';
import 'game_page_components.dart';

class ChessPage extends StatelessWidget {
  const ChessPage({super.key, required this.controller});

  final ChessController controller;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final model = controller.model;
      return GamePageLayout(
        status: model.status.tr,
        subtitle: 'game.chess.subtitle'.tr,
        board: AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: model.board.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
            ),
            itemBuilder: (context, index) {
              final row = index ~/ 8;
              final column = index % 8;
              final piece = model.board[index];
              final selected = model.selected == index;
              final squareColor = selected
                  ? AppColors.lightOrange
                  : (row + column).isEven
                  ? AppColors.backgroundColor
                  : AppColors.whiteColor;
              final pieceColor = piece.isEmpty
                  ? Colors.transparent
                  : piece == piece.toUpperCase()
                  ? AppColors.darkBlue
                  : AppColors.gray75Color;

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => controller.selectOrMove(index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: squareColor,
                      border: selected
                          ? Border.all(color: AppColors.darkOrange, width: 2)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: piece.isEmpty
                        ? null
                        : FittedBox(
                            child: Text(
                              _pieceGlyph(piece),
                              style: TextStyle(
                                color: pieceColor,
                                fontSize: 40,
                                height: 1,
                              ),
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

  static String _pieceGlyph(String piece) => switch (piece.toLowerCase()) {
    'k' => '♚',
    'q' => '♛',
    'r' => '♜',
    'b' => '♝',
    'n' => '♞',
    'p' => '♟',
    _ => '',
  };
}

Widget buildChessPage(ChangeNotifier controller) =>
    ChessPage(controller: controller as ChessController);
