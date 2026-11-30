import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWeb;
import 'package:sqflite_ffi/sqflite_ffi.dart' show sqfliteDatabaseFactoryFfi;

import 'views/home_view.dart';
import 'models/database_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else {
    databaseFactory = sqfliteDatabaseFactoryFfi;
    final supportDirectory = await getApplicationSupportDirectory();
    await databaseFactory.setDatabasesPath(
      p.join(supportDirectory.path, 'databases'),
    );
  }
  await DatabaseService.loadCache();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bee2Gether',
      debugShowCheckedModeBanner: false,
      home: const HomeView(),
    );
  }
}
