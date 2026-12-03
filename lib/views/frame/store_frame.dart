import 'package:material_ui/material_ui.dart';
// styles
// import 'package:bee2gether/assets/theme/app_shapes.dart';
// import 'package:bee2gether/assets/theme/app_colors.dart';
import 'package:bee2gether/core/theme/text_styles.dart';
import 'package:bee2gether/models/i18n.dart';

class StoreFrame extends StatelessWidget {
  const StoreFrame({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('store.payment'.tr, style: AppTextStyles.mainTitle),
    );
  }
}
