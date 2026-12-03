import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_toolbar.dart';
import '../models/gameCatalogModel.dart';
import '../controllers/gameControllerFactory.dart';
import '../models/i18n.dart';
import '../services/online_game_bridge.dart';
import '../services/room_connection_service.dart';
import 'game_page/tic_tac_toe_page.dart';
import 'game_page/dots_and_boxes_page.dart';
import 'game_page/chess_page.dart';
import 'game_page/connect_four_page.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

String? _visibleOnlineMatchId;

Future<void> openIncomingOnlineGame(OnlineGameMatch match) async {
  if (_visibleOnlineMatchId == match.matchId) return;
  final game = gameInfoFor(match.gameType);
  final navigator = appNavigatorKey.currentState;
  if (game == null || navigator == null) return;

  _visibleOnlineMatchId = match.matchId;
  await navigator.push<void>(
    MaterialPageRoute<void>(
      builder: (_) => GameHostPage(
        game: game,
        controller: createGameController(match.gameType),
        onToolbarSelected: (_) {},
        onlineMatch: match,
      ),
    ),
  );
  if (_visibleOnlineMatchId == match.matchId) _visibleOnlineMatchId = null;
}

void closeIncomingOnlineGame(String matchId) {
  if (_visibleOnlineMatchId != matchId) return;
  final navigator = appNavigatorKey.currentState;
  if (navigator?.canPop() == true) navigator!.pop();
}

/// Opens the selected game's page and keeps the app toolbar available.
Future<void> newPage(
  BuildContext context,
  String gameId, {
  required ValueChanged<int> onToolbarSelected,
}) async {
  final game = gameInfoFor(gameId);
  if (game == null) return;
  const onlineGames = {'tictactoe', 'dotsandboxes', 'chess', 'connectfour'};
  OnlineGameMatch? onlineMatch;
  if (onlineGames.contains(gameId)) {
    try {
      onlineMatch = await RoomConnectionService.instance.startOnlineGame(
        gameId,
      );
    } catch (error) {
      final message =
          error is StateError && error.message == 'Your partner is offline.'
          ? 'game.partner_offline'.tr
          : 'game.online_start_failed'.tr;
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    _visibleOnlineMatchId = onlineMatch.matchId;
  }

  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => GameHostPage(
        game: game,
        controller: createGameController(gameId),
        onToolbarSelected: onToolbarSelected,
        onlineMatch: onlineMatch,
      ),
    ),
  );
  if (onlineMatch != null && _visibleOnlineMatchId == onlineMatch.matchId) {
    _visibleOnlineMatchId = null;
  }
}

class GameHostPage extends StatefulWidget {
  const GameHostPage({
    super.key,
    required this.game,
    required this.controller,
    required this.onToolbarSelected,
    this.onlineMatch,
  });

  final GameInfo game;
  final ChangeNotifier controller;
  final ValueChanged<int> onToolbarSelected;
  final OnlineGameMatch? onlineMatch;

  @override
  State<GameHostPage> createState() => _GameHostPageState();
}

class _GameHostPageState extends State<GameHostPage> {
  OnlineGameBridge? _onlineBridge;

  @override
  void initState() {
    super.initState();
    final match = widget.onlineMatch;
    if (match != null) {
      _onlineBridge = OnlineGameBridge(
        controller: widget.controller,
        match: match,
      )..addListener(_handleOnlineStateChanged);
      _onlineBridge!.start();
    }
  }

  void _handleOnlineStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _onlineBridge?.removeListener(_handleOnlineStateChanged);
    _onlineBridge?.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(
      title: Text(widget.game.title),
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    body: _onlineBridge == null
        ? _buildGamePage()
        : Column(
            children: [
              _onlineStatusPanel(),
              Expanded(
                child: AbsorbPointer(
                  absorbing: !_onlineBridge!.canInteract,
                  child: _buildGamePage(),
                ),
              ),
            ],
          ),
    bottomNavigationBar: AppToolbar(
      currentIndex: 3,
      onSelected: (index) {
        Navigator.of(context).pop();
        widget.onToolbarSelected(index);
      },
    ),
  );

  Widget _onlineStatusPanel() {
    final bridge = _onlineBridge!;
    final connection = RoomConnectionService.instance;
    final status = !connection.isPartnerOnline
        ? 'game.waiting_partner_reconnect'.tr
        : bridge.isFinished
        ? 'game.finished_restart_together'.tr
        : bridge.isMyTurn
        ? 'game.your_turn'.tr
        : 'game.partner_turn'.tr;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.yellowColor,
        border: Border.all(color: AppColors.blackColor, width: 2),
        boxShadow: const [
          BoxShadow(
            color: AppColors.blackColor,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Text(
        status,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.blackColor,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildGamePage() => switch (widget.game.id) {
    'tictactoe' => buildTicTacToePage(widget.controller),
    'dotsandboxes' => buildDotsAndBoxesPage(widget.controller),
    'chess' => buildChessPage(widget.controller),
    'connectfour' => buildConnectFourPage(widget.controller),
    _ => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text('game.not_implemented'.tr),
      ),
    ),
  };
}
