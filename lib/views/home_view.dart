import 'package:material_ui/material_ui.dart';

import 'package:bee2gether/core/theme/app_toolbar.dart';
import 'package:bee2gether/core/theme/app_colors.dart';
// import 'package:bee2gether/assets/theme/text_styles.dart';
// import 'package:bee2gether/assets/theme/app_shapes.dart';

import 'frame/home_frame.dart';
import 'frame/store_frame.dart';
import 'frame/diarys_frame.dart';
import 'frame/games_frame.dart';
import 'frame/settings_frame.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() =>
      _HomeViewState();
}

class _HomeViewState
    extends State<HomeView> {

  int pageIndex = 0;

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

      body: pages[pageIndex],

      backgroundColor: AppColors.backgroundColor,

      bottomNavigationBar: AppToolbar(
        currentIndex: pageIndex,

        onSelected: (index) {

          setState(() {
            pageIndex = index;
          });
        },
      ),
    );
  }
}