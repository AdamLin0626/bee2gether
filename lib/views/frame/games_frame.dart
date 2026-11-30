import 'package:bee2gether/core/theme/icon_msgr.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/i18n/i18n.dart';

// styles
import 'package:bee2gether/core/theme/app_shapes.dart';
import 'package:bee2gether/core/theme/app_colors.dart';
import 'package:bee2gether/core/theme/text_styles.dart';
import 'package:bee2gether/core/theme/icon_msgr.dart';
import 'package:flutter_svg/flutter_svg.dart';

class GamesFrame extends StatelessWidget {
  const GamesFrame({super.key});

  @override
  Widget build(BuildContext context) {

    return Container(
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(elevation: 1,
            color: AppColors.greenColor,
            shape: RoundedRectangleBorder(
              borderRadius: AppShapes.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: (){},
              child: Padding(
                padding: const EdgeInsetsGeometry.all(8.0),
                child: Row(
                  children: [
                    SvgPicture.asset("assets/icons/games.svg"),
                    SvgPicture.asset("assets/icons/games.svg"),
                    SvgPicture.asset("assets/icons/games.svg"),
                  ],
                ),
              ),
            ),
          )
          ]
        )
      )
    );
  }
}