import 'package:bee2gether/core/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'app_colors.dart';
import 'icon_msgr.dart';
import '../../models/i18n.dart';
import 'app_style.dart' hide IconSize;

// 定義導覽項目資料結構（包含圖示、標籤文字與專屬撞色）
class _ToolbarItemData {
  final String icon;
  final String label;
  final Color accentColor;

  const _ToolbarItemData({
    required this.icon,
    required this.label,
    required this.accentColor,
  });
}

class AppToolbar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelected;

  const AppToolbar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _ToolbarItemData(
        icon: AppIcon.home.svg,
        label: 'home'.tr,
        accentColor: AppColors.darkOrange, // 暖橘
      ),
      _ToolbarItemData(
        icon: AppIcon.diary.svg,
        label: 'diary'.tr,
        accentColor: AppColors.darkYellow, // 亮芥末黃
      ),
      _ToolbarItemData(
        icon: AppIcon.payment.svg,
        label: 'payment'.tr,
        accentColor: AppColors.darkGreen, // 活力薄荷綠
      ),
      _ToolbarItemData(
        icon: AppIcon.games.svg,
        label: 'games'.tr,
        accentColor: AppColors.darkRed, // 泡泡糖亮粉
      ),
      _ToolbarItemData(
        icon: AppIcon.settings.svg,
        label: 'setup'.tr,
        accentColor: AppColors.darkBlue, // 電光天空藍
      ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.backgroundColor, // 復古奶油白底色
            borderRadius: BorderRadius.circular(99),
            // 改為單層粗黑外框
            border: Border.all(
              color: AppColors.gray75Color,
              width: 3.0,
            ),
            boxShadow: const [
              // 保留 Maximalism 實心硬陰影
              BoxShadow(
                color: AppColors.gray75Color,
                offset: Offset(4, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              items.length,
              (index) => _NavItem(
                icon: items[index].icon,
                label: items[index].label,
                accentColor: items[index].accentColor,
                selected: currentIndex == index,
                onTap: () => onSelected(index),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const inkBlack = Color(0xFF1E1E1E);
    final iconColor = selected ? AppColors.backgroundColor : inkBlack;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutBack,
        padding: EdgeInsets.symmetric(
          horizontal: selected ? 40 : 10,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: selected ? accentColor : Colors.transparent,
          border: Border.all(
            color: selected ? inkBlack : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: inkBlack,
                    offset: Offset(2, 3),
                    blurRadius: 0,
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              icon,
              width: IconSize.extra,
              height: null,
              colorFilter: ColorFilter.mode(
                iconColor,
                BlendMode.srcIn,
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              alignment: Alignment.centerLeft,
              child: selected
                  ? Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: TextStyle(
                          color: iconColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
