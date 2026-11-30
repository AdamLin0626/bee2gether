import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWeb;
import 'package:sqflite_ffi/sqflite_ffi.dart'
    show sqfliteDatabaseFactoryFfi, sqfliteFfiInit;

import 'views/home_view.dart';
import 'models/get_app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // 1. Web 網頁版
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    // 2. 桌面端 (Windows / Linux / macOS) 才啟用 FFI
    sqfliteFfiInit();
    databaseFactory = sqfliteDatabaseFactoryFfi;

    final supportDirectory = await getApplicationSupportDirectory();
    await databaseFactory.setDatabasesPath(
      p.join(supportDirectory.path, 'databases'),
    );
  }
  // 3. Android (APK) 與 iOS 維持預設原生 sqflite，無需任何額外設定

  // 加上 try-catch 防呆，避免任何資料庫異常導致 APK 卡在白底 Logo 畫面
  try {
    await AppSettings.init();
  } catch (e, stack) {
    debugPrint('AppSettings 初始化失敗: $e\n$stack');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 使用 ListenableBuilder 監聽全域設定，切換語系時全 App 自動刷新
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Bee2Gether',
          debugShowCheckedModeBanner: false,
          home: const HomeView(),
        );
      },
    );
  }
}
