import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_ui/material_ui.dart';

import 'package:bee2gether/core/theme/app_toolbar.dart';
import 'package:bee2gether/core/theme/app_colors.dart';

import 'frame/home_frame.dart';
import 'frame/store_frame.dart';
import 'frame/diarys_frame.dart';
import 'frame/games_frame.dart';
import 'frame/settings_frame.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int pageIndex = 0;
  bool isToolbarCollapsed = false;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = const [
      HomeFrame(),
      DiarysFrame(),
      StoreFrame(),
      GamesFrame(),
      SettingsFrame(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      // 讓內容延伸到底部懸浮 Toolbar 後方，視覺更連貫
      extendBody: true,

      // 監聽各個 Frame 內部的滾動方向
      body: SafeArea(
        top: true,
        bottom: false,
        child: NotificationListener<UserScrollNotification>(
          onNotification: (notification) {
            if (notification.direction == ScrollDirection.reverse &&
                !isToolbarCollapsed) {
              // 往下滑動瀏覽內容 -> 收合為右下角小圓
              setState(() => isToolbarCollapsed = true);
            }
            return false;
          },
          child: pages[pageIndex],
        ),
      ),

      bottomNavigationBar: AppToolbar(
        currentIndex: pageIndex,
        isCollapsed: isToolbarCollapsed,
        // 點擊右下角小圓時重新展開
        onExpand: () {
          setState(() => isToolbarCollapsed = false);
        },
        onSelected: (index) {
          setState(() {
            pageIndex = index;
            // 切換分頁時確保為展開狀態
            isToolbarCollapsed = false;
          });
        },
      ),
    );
  }
}
