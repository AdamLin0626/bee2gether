import 'package:bee2gether/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bee2gether/models/gameCatalogModel.dart';
import 'package:bee2gether/views/game_page.dart';

class GamesFrame extends StatelessWidget {
  const GamesFrame({super.key, required this.onToolbarSelected});

  final ValueChanged<int> onToolbarSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: gameCatalog.length,
      itemBuilder: (context, index) {
        final game = gameCatalog[index];

        return Card(
          margin: EdgeInsets.zero,
          color: AppColors.whiteColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide(color: AppColors.gray25Color),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () =>
                newPage(context, game.id, onToolbarSelected: onToolbarSelected),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(game.icon, size: 30, color: AppColors.darkRed),
                  const SizedBox(height: 8),
                  Text(
                    game.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.blackColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    game.description,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.gray75Color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
