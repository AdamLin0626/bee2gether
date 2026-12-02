import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'app_colors.dart';
import 'icon_msgr.dart';
import 'app_style.dart';

// 僅保留圖示與專屬撞色
class _ToolbarItemData {
  final String icon;
  final Color accentColor;

  const _ToolbarItemData({
    required this.icon,
    required this.accentColor,
  });
}

class AppToolbar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onSelected;
  final bool isCollapsed;
  final VoidCallback? onExpand;

  const AppToolbar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
    this.isCollapsed = false,
    this.onExpand,
  });

  @override
  State<AppToolbar> createState() => _AppToolbarState();
}

class _AppToolbarState extends State<AppToolbar> {
  // 內部展開狀態（當使用者主動點擊小圓時，即使尚未反向捲動也會保持展開）
  late bool _collapsed;

  @override
  void initState() {
    super.initState();
    _collapsed = widget.isCollapsed;
  }

  @override
  void didUpdateWidget(covariant AppToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCollapsed != widget.isCollapsed) {
      _collapsed = widget.isCollapsed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      _ToolbarItemData(
        icon: AppIcon.home.svg,
        accentColor: AppColors.darkOrange,
      ),
      _ToolbarItemData(
        icon: AppIcon.diary.svg,
        accentColor: AppColors.darkYellow,
      ),
      _ToolbarItemData(
        icon: AppIcon.payment.svg,
        accentColor: AppColors.darkGreen,
      ),
      _ToolbarItemData(
        icon: AppIcon.games.svg,
        accentColor: AppColors.darkRed,
      ),
      _ToolbarItemData(
        icon: AppIcon.settings.svg,
        accentColor: AppColors.darkBlue,
      ),
    ];

    final activeItem = items[widget.currentIndex.clamp(0, items.length - 1)];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        // 靠右下對齊，收合時才會自然縮向右下角
        child: Align(
          alignment: Alignment.bottomRight,
          heightFactor: 1,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // 展開時佔滿可用寬度，收合時縮成 68x68 的正圓按鈕
              final targetWidth = _collapsed ? 68.0 : constraints.maxWidth;
              final targetHeight = _collapsed ? 68.0 : 80.0;

              return GestureDetector(
                onTap: _collapsed
                    ? () {
                        setState(() {
                          _collapsed = false;
                        });
                        widget.onExpand?.call();
                      }
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOutCubic,
                  width: targetWidth,
                  height: targetHeight,
                  padding: EdgeInsets.symmetric(
                    horizontal: _collapsed ? 0 : itemPadding.small,
                  ),
                  decoration: BoxDecoration(
                    // 收合時整顆圓球變成當前分頁的撞色，視覺更鮮明
                    color: _collapsed
                        ? activeItem.accentColor
                        : AppColors.backgroundColor,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.gray75Color,
                      width: 3.0,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.gray75Color,
                        offset: Offset(4, 6),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, contentConstraints) {
                      final minimumNavWidth =
                          items.length * (IconSize.small + 5);
                      final showNavItems =
                          !_collapsed &&
                          contentConstraints.maxWidth >= minimumNavWidth;

                      return showNavItems
                          ? Row(
                              children: List.generate(
                                items.length,
                                (index) => Expanded(
                                  child: _NavItem(
                                    icon: items[index].icon,
                                    accentColor: items[index].accentColor,
                                    selected: widget.currentIndex == index,
                                    onTap: () => widget.onSelected(index),
                                  ),
                                ),
                              ),
                            )
                          : Center(
                              child: SvgPicture.asset(
                                activeItem.icon,
                                width: IconSize.large,
                                colorFilter: ColorFilter.mode(
                                  _collapsed
                                      ? AppColors.backgroundColor
                                      : AppColors.gray75Color,
                                  BlendMode.srcIn,
                                ),
                              ),
                            );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor =
        selected ? AppColors.backgroundColor : AppColors.gray75Color;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Keep each item within its equal share of the toolbar.
        final iconWidth = (constraints.maxWidth - 5)
            .clamp(0.0, IconSize.large)
            .toDouble();
        final maxHorizontalPadding =
            ((constraints.maxWidth - iconWidth - 5) / 2)
                .clamp(0.0, 24.0)
                .toDouble();
        final horizontalPadding = selected
            ? maxHorizontalPadding
            : maxHorizontalPadding.clamp(0.0, 10.0).toDouble();

        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox.expand(
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: selected ? accentColor : Colors.transparent,
                  border: Border.all(
                    color: selected
                        ? AppColors.gray75Color
                        : Colors.transparent,
                    width: 2.5,
                  ),
                  boxShadow: selected
                      ? const [
                          BoxShadow(
                            color: AppColors.gray75Color,
                            offset: Offset(2, 3),
                            blurRadius: 0,
                          ),
                        ]
                      : [],
                ),
                child: SvgPicture.asset(
                  icon,
                  width: iconWidth,
                  colorFilter: ColorFilter.mode(
                    iconColor,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
