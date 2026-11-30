import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

class AppShapes {
  AppShapes._();

// shapes
  static const none =
      BorderRadius.all(Radius.circular(4));

  static const medium =
      BorderRadius.all(Radius.circular(12));


  static const large =
      BorderRadius.all(Radius.circular(24));

  static const round =
      BorderRadius.all(Radius.circular(999));

// divider
  static const divider = Divider(
    thickness: 2,
    color: AppColors.gray50Color,
  );

  static const thickDivider = Divider(
    thickness: 1,
    color: AppColors.gray50Color,
  );
  
}