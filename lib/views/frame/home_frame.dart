import 'package:bee2gether/core/theme/app_style.dart';
import 'package:material_ui/material_ui.dart';

// import 'package:bee2gether/core/i18n/i18n.dart';
import '../../models/get_app_settings.dart';

// styles
import 'package:flutter_svg/flutter_svg.dart';

// import '../../core/theme/app_shapes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/icon_msgr.dart';

class HomeFrame extends StatelessWidget {
  const HomeFrame({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.transparentColor,
      width: double.infinity,
      height: double.infinity,
      padding: EdgeInsets.all(itemPadding.top),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, 
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text.rich(
              TextSpan(
                style: AppTextStyles.content.copyWith(
                  color: AppColors.gray75Color,
                ),
                children: [
                  TextSpan(
                    text: AppSettings.getValue('A_name', defaultValue: 'A'),
                  ),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: itemPadding.small),
                      child: SvgPicture.asset(
                        'assets/icons/heart.svg',
                        colorFilter: const ColorFilter.mode(
                          AppColors.redColor, 
                          BlendMode.srcIn
                        ),
                        width: IconSize.medium,
                        height: null,
                      ),
                    ),
                  ),
                  TextSpan(
                    text: AppSettings.getValue('B_name', defaultValue: 'B'),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const SizedBox(width: 8), // 避免名字過長時與右側鈴鐺完全貼死

          // TopRight
          SvgPicture.asset(
            'assets/icons/notification.svg',
            width: IconSize.large,
            height: null,
            colorFilter: const ColorFilter.mode(
              AppColors.gray75Color,
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }
}
