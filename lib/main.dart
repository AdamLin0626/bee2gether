import 'dart:async';

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWeb;
import 'package:sqflite_ffi/sqflite_ffi.dart'
    show sqfliteDatabaseFactoryFfi, sqfliteFfiInit;

import 'models/gameCatalogModel.dart';
import 'models/get_app_settings.dart';
import 'models/i18n.dart';
import 'models/onboarding_store.dart';
import 'services/room_connection_service.dart';
import 'views/home_view.dart';
import 'views/game_page.dart'
    show appNavigatorKey, closeIncomingOnlineGame, openIncomingOnlineGame;
import 'views/loading_page.dart';
import 'views/pairing_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

Future<void> _configureDatabase() async {
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    sqfliteFfiInit();
    databaseFactory = sqfliteDatabaseFactoryFfi;

    final supportDirectory = await getApplicationSupportDirectory();
    await databaseFactory.setDatabasesPath(
      p.join(supportDirectory.path, 'databases'),
    );
  }
  // Android and iOS continue to use the default native sqflite factory.
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final RoomConnectionService _connection = RoomConnectionService.instance;
  bool _isReady = false;
  bool _requiresPairing = false;
  OnlineGameMatch? _pendingIncomingMatch;
  String? _activeInviteMatchId;
  Object? _startupError;
  String _loadingMessage = 'loading.preparing';

  @override
  void initState() {
    super.initState();
    _connection.onIncomingGameStart = _handleIncomingGameStart;
    _connection.onIncomingGameEnd = _handleIncomingGameEnd;
    unawaited(_initializeApp());
  }

  void _handleIncomingGameStart(OnlineGameMatch match) {
    if (!_isReady) {
      _pendingIncomingMatch = match;
      return;
    }
    if (_activeInviteMatchId == match.matchId) return;
    _activeInviteMatchId = match.matchId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final context = appNavigatorKey.currentContext;
      final game = gameInfoFor(match.gameType);
      if (context == null || game == null) {
        _activeInviteMatchId = null;
        _pendingIncomingMatch = match;
        return;
      }
      unawaited(_showIncomingGameInvite(context, match, game));
    });
  }

  Future<void> _showIncomingGameInvite(
    BuildContext context,
    OnlineGameMatch match,
    GameInfo game,
  ) async {
    try {
      final accepted = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text(game.title),
          content: Text('game.invite.message'.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('game.invite.decline'.tr),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('game.invite.accept'.tr),
            ),
          ],
        ),
      );

      if (!mounted) return;
      if (accepted == true) {
        if (_connection.acceptGameInvitation(match)) {
          await openIncomingOnlineGame(match);
        }
      } else {
        _connection.endOnlineGame(match.matchId);
      }
    } catch (error, stackTrace) {
      debugPrint('Could not show game invitation: $error\n$stackTrace');
      _connection.endOnlineGame(match.matchId);
    } finally {
      if (_activeInviteMatchId == match.matchId) {
        _activeInviteMatchId = null;
      }
    }
  }

  void _handleIncomingGameEnd(String matchId) {
    if (_pendingIncomingMatch?.matchId == matchId) {
      _pendingIncomingMatch = null;
    }
    if (_activeInviteMatchId == matchId) {
      if (appNavigatorKey.currentState?.canPop() == true) {
        appNavigatorKey.currentState!.pop();
      }
      _activeInviteMatchId = null;
      return;
    }
    closeIncomingOnlineGame(matchId);
  }

  Future<void> _initializeApp() async {
    try {
      await _configureDatabase();
      if (!mounted) return;

      setState(() {
        _loadingMessage = 'loading.language_settings';
      });
      await AppSettings.init();
      if (!mounted) return;
      final pairing = await OnboardingStore.loadPairing();
      if (!mounted) return;

      setState(() {
        _requiresPairing = pairing == null;
        _isReady = true;
      });
      if (pairing != null) unawaited(_connection.reconnect(pairing));
      final pendingMatch = _pendingIncomingMatch;
      if (pendingMatch != null) {
        _pendingIncomingMatch = null;
        _handleIncomingGameStart(pendingMatch);
      }
    } catch (error, stackTrace) {
      debugPrint('App initialization failed: $error\n$stackTrace');
      if (!mounted) return;

      setState(() {
        _startupError = error;
      });
    }
  }

  void _retryInitialization() {
    setState(() {
      _startupError = null;
      _loadingMessage = 'loading.preparing';
    });
    unawaited(_initializeApp());
  }

  Future<void> _completePairing(PairingDetails pairing) async {
    await OnboardingStore.savePairing(pairing);
    if (!mounted) return;
    setState(() {
      _requiresPairing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (context, _) {
        return MaterialApp(
          navigatorKey: appNavigatorKey,
          title: 'app.name'.tr,
          debugShowCheckedModeBanner: false,
          home: !_isReady
              ? LoadingPage(
                  message: _loadingMessage,
                  hasError: _startupError != null,
                  onRetry: _retryInitialization,
                )
              : _requiresPairing
              ? PairingPage(onPaired: _completePairing)
              : const HomeView(),
        );
      },
    );
  }
}
