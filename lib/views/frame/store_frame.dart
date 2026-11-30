import 'package:material_ui/material_ui.dart';
import '../../models/i18n.dart';
// styles
// import 'package:bee2gether/assets/theme/app_shapes.dart';
// import 'package:bee2gether/assets/theme/app_colors.dart';
import 'package:bee2gether/core/theme/text_styles.dart';


class StoreFrame extends StatelessWidget {
  const StoreFrame({super.key});

  @override
  Widget build(BuildContext context) {

    return Center(
      child: Text(
        'payment'.tr,
        style: AppTextStyles.mainTitle,
      ),
    );
  }
}