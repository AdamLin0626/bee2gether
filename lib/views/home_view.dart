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

    pages = [
      HomeFrame(),
      DiarysFrame(),
      StoreFrame(),
      GamesFrame(onToolbarSelected: _onToolbarSelected),
      SettingsFrame(),
    ];
  }

  void _onToolbarSelected(int index) {
    if (!mounted) return;
    setState(() {
      pageIndex = index;
      isToolbarCollapsed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      // 讓可捲動內容停在底部懸浮工具列上方，不被遮住
      extendBody: false,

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
        onSelected: _onToolbarSelected,
      ),
    );
  }
}
