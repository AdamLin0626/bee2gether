import 'package:material_ui/material_ui.dart';
import 'package:bee2gether/core/i18n/i18n.dart';

// styles
// import 'package:bee2gether/assets/theme/app_shapes.dart';
// import 'package:bee2gether/assets/theme/app_colors.dart';
import 'package:bee2gether/core/theme/text_styles.dart';


class SettingsFrame extends StatelessWidget {
  const SettingsFrame({super.key});

  @override
  Widget build(BuildContext context) {

    return Center(
      child: Text(
        'Settings'.tr,
        style: AppTextStyles.mainTitle,
      ),
    );
  }
}