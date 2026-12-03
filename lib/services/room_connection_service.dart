import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';

import '../models/onboarding_store.dart';
import 'mqtt_client_factory.dart';

enum RoomConnectionPhase {
  idle,
  connecting,
  waitingForPartner,
  paired,
  roomFull,
  failed,
}

class RoomParticipant {
  const RoomParticipant({
    required this.id,
    required this.name,
    required this.online,
  });

  final String id;
  final String name;
  final bool online;
}

class OnlineGameMatch {
  const OnlineGameMatch({
    required this.gameType,
    required this.matchId,
    required this.hostId,
  });

  final String gameType;
  final String matchId;
  final String hostId;
}

class OnlineGameState {
  const OnlineGameState({
    required this.gameType,
    required this.matchId,
    required this.playerId,
    required this.revision,
    required this.state,
  });

  final String gameType;
  final String matchId;
  final String playerId;
  final int revision;
  final Map<String, dynamic> state;
}

class RoomConnectionService extends ChangeNotifier {
  RoomConnectionService._();

  static final RoomConnectionService instance = RoomConnectionService._();
  static const _topicPrefix = 'bee2gether/pair/v1';
  static const _presenceDelay = Duration(milliseconds: 700);
  static const _supportedGames = {
    'tictactoe',
    'dotsandboxes',
    'chess',
    'connectfour',
  };

  final Map<String, RoomParticipant> _players = {};
  final Map<String, OnlineGameState> _latestGameStates = {};
  final Map<String, ValueChanged<OnlineGameState>> _gameListeners = {};
  final Set<String> _acceptedMatches = {};
  final Random _random = Random.secure();

  MqttClient? _client;
  StreamSubscription? _updatesSubscription;
  RoomConnectionPhase _phase = RoomConnectionPhase.idle;
  String _roomCode = '';
  String _playerId = '';
  String _partnerId = '';
  String? _debugError;
  bool _localPlayerJoined = false;
  OnlineGameMatch? _activeMatch;
  OnlineGameMatch? _pendingIncomingMatch;
  ValueChanged<OnlineGameMatch>? _onIncomingGameStart;
  ValueChanged<String>? onIncomingGameEnd;

  RoomConnectionPhase get phase => _phase;
  String get roomCode => _roomCode;
  String get playerId => _playerId;
  String? get debugError => _debugError;
  OnlineGameMatch? get activeMatch => _activeMatch;
  OnlineGameState? latestGameState(String matchId) =>
      _latestGameStates[matchId];
  RoomParticipant? get partner {
    if (_partnerId.isNotEmpty) return _players[_partnerId];
    for (final player in _players.values) {
      if (player.id != _playerId && player.online) return player;
    }
    return null;
  }

  bool get isBusy =>
      _phase == RoomConnectionPhase.connecting ||
      _phase == RoomConnectionPhase.waitingForPartner;

  bool get isPartnerOnline =>
      partner?.online == true &&
      _client?.connectionStatus?.state == MqttConnectionState.connected;

  bool isMatchAccepted(String matchId) => _acceptedMatches.contains(matchId);

  set onIncomingGameStart(ValueChanged<OnlineGameMatch>? callback) {
    _onIncomingGameStart = callback;
    final pending = _pendingIncomingMatch;
    if (callback != null && pending != null) {
      _pendingIncomingMatch = null;
      callback(pending);
    }
  }

  Future<void> createRoom() async {
    _partnerId = '';
    final code = _random.nextInt(1000000).toString().padLeft(6, '0');
    await _connectToRoom(code);
  }

  Future<void> joinRoom(String roomCode) async {
    final normalizedCode = roomCode.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(normalizedCode)) {
      _phase = RoomConnectionPhase.failed;
      _debugError = 'Invalid room code.';
      notifyListeners();
      return;
    }
    _partnerId = '';
    await _connectToRoom(normalizedCode);
  }

  Future<void> reconnect(PairingDetails pairing) async {
    if (_client != null || isBusy) return;
    _partnerId = pairing.partnerId;
    await _connectToRoom(pairing.roomCode, existingPlayerId: pairing.playerId);
  }

  Future<void> _connectToRoom(String code, {String? existingPlayerId}) async {
    if (isBusy) return;
    await _closeClient(_client);
    _client = null;
    _players.clear();
    _localPlayerJoined = false;
    _debugError = null;
    _roomCode = code;
    _playerId = existingPlayerId ?? _randomId(12);
    _phase = RoomConnectionPhase.connecting;
    notifyListeners();

    final clientId = 'bee-${_randomId(12)}';
    final client = createPlatformMqttClient(clientId);
    _client = client;
    client
      ..keepAlivePeriod = 20
      ..connectTimeoutPeriod = 12000
      ..autoReconnect = true
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean()
          .withWillTopic(_playerTopic)
          .withWillMessage(_presencePayload(online: false))
          .withWillQos(MqttQos.atLeastOnce)
          .withWillRetain();

    client.onDisconnected = () {
      if (_client != client || _phase == RoomConnectionPhase.idle) return;
      if (_phase == RoomConnectionPhase.waitingForPartner ||
          _phase == RoomConnectionPhase.paired) {
        _phase = RoomConnectionPhase.connecting;
        notifyListeners();
      }
    };
    client.onAutoReconnected = () {
      if (_client != client) return;
      unawaited(_publishPresence(client, online: true));
    };

    try {
      final status = await client.connect();
      if (_client != client) return;
      if (status?.state != MqttConnectionState.connected) {
        throw StateError('The MQTT broker did not accept the connection.');
      }

      _updatesSubscription = client.updates?.listen(
        _handleMessages,
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('MQTT room stream failed: $error\n$stackTrace');
        },
      );
      final subscription = client.subscribe(
        '$_roomTopic/#',
        MqttQos.atLeastOnce,
      );
      if (subscription == null) {
        throw StateError('The MQTT room subscription failed.');
      }

      await Future<void>.delayed(_presenceDelay);
      if (_client != client) return;

      final otherPlayers = _players.values.where((player) => player.online);
      if (_partnerId.isEmpty && otherPlayers.length >= 2) {
        _phase = RoomConnectionPhase.roomFull;
        notifyListeners();
        await _closeClient(client);
        if (_client == client) _client = null;
        return;
      }

      await _publishPresence(client, online: true);
      if (_client != client) return;
      _players[_playerId] = RoomParticipant(
        id: _playerId,
        name: 'Player',
        online: true,
      );
      _localPlayerJoined = true;
      _phase = RoomConnectionPhase.waitingForPartner;
      notifyListeners();
      _checkForPartner();
    } catch (error, stackTrace) {
      debugPrint('Could not connect to the pairing room: $error\n$stackTrace');
      if (_client != client) return;
      _debugError = error.toString();
      _phase = RoomConnectionPhase.failed;
      notifyListeners();
      await _closeClient(client);
      if (_client == client) _client = null;
    }
  }

  Future<OnlineGameMatch> startOnlineGame(String gameType) async {
    if (!_supportedGames.contains(gameType)) {
      throw ArgumentError.value(gameType, 'gameType', 'Unsupported game.');
    }
    if (_activeMatch != null) throw StateError('A game is already active.');

    final match = OnlineGameMatch(
      gameType: gameType,
      matchId: '${DateTime.now().millisecondsSinceEpoch}-${_randomId(6)}',
      hostId: _playerId,
    );
    _activeMatch = match;
    _latestGameStates.remove(match.matchId);
    try {
      _publishJson('$_roomTopic/games/session', {
        'kind': 'game-session',
        'active': true,
        'gameType': match.gameType,
        'matchId': match.matchId,
        'hostId': match.hostId,
        'playerId': _playerId,
      }, retain: true);
    } catch (_) {
      if (_activeMatch?.matchId == match.matchId) _activeMatch = null;
      rethrow;
    }
    notifyListeners();
    return match;
  }

  bool acceptGameInvitation(OnlineGameMatch match) {
    final activeMatch = _activeMatch;
    if (activeMatch?.matchId != match.matchId) return false;

    _acceptedMatches.add(match.matchId);
    _publishJson(
      '$_roomTopic/games/session',
      {
        'kind': 'game-accepted',
        'gameType': match.gameType,
        'matchId': match.matchId,
        'hostId': match.hostId,
        'playerId': _playerId,
      },
      retain: false,
      throwIfOffline: false,
    );
    notifyListeners();
    return true;
  }

  void addGameListener(String matchId, ValueChanged<OnlineGameState> listener) {
    _gameListeners[matchId] = listener;
    final current = _latestGameStates[matchId];
    if (current != null) listener(current);
  }

  void removeGameListener(String matchId) {
    _gameListeners.remove(matchId);
  }

  void publishGameState({
    required String matchId,
    required int revision,
    required Map<String, dynamic> state,
  }) {
    final match = _activeMatch;
    if (match == null || match.matchId != matchId || !isPartnerOnline) return;
    _publishJson(
      '$_roomTopic/games/$matchId/state',
      {
        'kind': 'game-state',
        'gameType': match.gameType,
        'matchId': matchId,
        'playerId': _playerId,
        'revision': revision,
        'state': state,
      },
      retain: true,
      throwIfOffline: false,
    );
  }

  void endOnlineGame(String matchId) {
    final match = _activeMatch;
    if (match == null || match.matchId != matchId) return;
    _publishJson(
      '$_roomTopic/games/session',
      {
        'kind': 'game-end',
        'gameType': match.gameType,
        'matchId': matchId,
        'hostId': match.hostId,
        'playerId': _playerId,
      },
      retain: true,
      throwIfOffline: false,
    );
    _finishMatch(matchId, notifyRemote: false);
  }

  void _handleMessages(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final event in messages) {
      final message = event.payload;
      if (message is! MqttPublishMessage) continue;

      try {
        final content = MqttPublishPayload.bytesToStringAsString(
          message.payload.message,
        );
        final decoded = jsonDecode(content);
        if (decoded is! Map<String, dynamic>) continue;

        final topic = event.topic;
        if (!topic.startsWith('$_roomTopic/')) continue;
        final relativeTopic = topic.substring(_roomTopic.length + 1);

        if (relativeTopic.startsWith('players/') &&
            relativeTopic.endsWith('/presence')) {
          _handlePresence(decoded);
        } else if (relativeTopic == 'games/session') {
          _handleGameSession(decoded);
        } else if (relativeTopic.startsWith('games/') &&
            relativeTopic.endsWith('/state')) {
          _handleGameState(decoded);
        }
      } catch (error) {
        debugPrint('Ignoring invalid room message: $error');
      }
    }
  }

  void _handlePresence(Map<String, dynamic> data) {
    final id = data['id']?.toString() ?? '';
    if (id.isEmpty || id == _playerId) return;
    if (data['online'] == true) {
      _players[id] = RoomParticipant(id: id, name: 'Player', online: true);
    } else {
      _players.remove(id);
    }
    _checkForPartner();
  }

  void _handleGameSession(Map<String, dynamic> data) {
    final kind = data['kind']?.toString();
    final matchId = data['matchId']?.toString() ?? '';
    final senderId = data['playerId']?.toString() ?? '';
    if (matchId.isEmpty || senderId.isEmpty || senderId == _playerId) return;
    if (_partnerId.isNotEmpty && senderId != _partnerId) return;

    if (kind == 'game-accepted') {
      final match = _activeMatch;
      if (match?.matchId == matchId &&
          match?.hostId == _playerId &&
          match?.gameType == data['gameType']?.toString()) {
        _acceptedMatches.add(matchId);
        notifyListeners();
      }
      return;
    }

    if (kind == 'game-end') {
      final match = _activeMatch;
      if (match?.matchId == matchId) {
        _finishMatch(matchId, notifyRemote: true);
      }
      return;
    }
    if (kind != 'game-session' || data['active'] != true) return;
    final gameType = data['gameType']?.toString() ?? '';
    final hostId = data['hostId']?.toString() ?? '';
    if (!_supportedGames.contains(gameType) || hostId.isEmpty) return;

    final current = _activeMatch;
    if (current != null) return;
    final match = OnlineGameMatch(
      gameType: gameType,
      matchId: matchId,
      hostId: hostId,
    );
    _activeMatch = match;
    _phase = RoomConnectionPhase.paired;
    if (_onIncomingGameStart != null) {
      _onIncomingGameStart!(match);
    } else {
      _pendingIncomingMatch = match;
    }
    notifyListeners();
  }

  void _handleGameState(Map<String, dynamic> data) {
    final matchId = data['matchId']?.toString() ?? '';
    final gameType = data['gameType']?.toString() ?? '';
    final senderId = data['playerId']?.toString() ?? '';
    final revisionValue = data['revision'];
    final rawState = data['state'];
    if (matchId.isEmpty ||
        !_supportedGames.contains(gameType) ||
        senderId.isEmpty ||
        (senderId != _playerId &&
            _partnerId.isNotEmpty &&
            senderId != _partnerId) ||
        revisionValue is! num ||
        rawState is! Map<String, dynamic>) {
      return;
    }

    final latest = _latestGameStates[matchId];
    final revision = revisionValue.toInt();
    if (latest != null && revision <= latest.revision) return;
    final received = OnlineGameState(
      gameType: gameType,
      matchId: matchId,
      playerId: senderId,
      revision: revision,
      state: rawState,
    );
    _latestGameStates[matchId] = received;
    _gameListeners[matchId]?.call(received);
  }

  void _finishMatch(String matchId, {required bool notifyRemote}) {
    if (_activeMatch?.matchId != matchId) return;
    _activeMatch = null;
    _acceptedMatches.remove(matchId);
    _latestGameStates.remove(matchId);
    _gameListeners.remove(matchId);
    if (notifyRemote) onIncomingGameEnd?.call(matchId);
    notifyListeners();
  }

  void _checkForPartner() {
    if (!_localPlayerJoined) return;

    final otherPlayers = _players.values
        .where((player) => player.online && player.id != _playerId)
        .toList();
    if (_partnerId.isEmpty && otherPlayers.length > 1) {
      _phase = RoomConnectionPhase.roomFull;
      notifyListeners();
      final client = _client;
      unawaited(_closeClient(client));
      if (_client == client) _client = null;
      return;
    }

    final matchedPlayer = _partnerId.isEmpty
        ? (otherPlayers.length == 1 ? otherPlayers.single : null)
        : _players[_partnerId];
    if (matchedPlayer?.online == true) {
      _partnerId = matchedPlayer!.id;
      _phase = RoomConnectionPhase.paired;
    } else {
      _phase = RoomConnectionPhase.waitingForPartner;
    }
    notifyListeners();
  }

  Future<void> reset() async {
    final client = _client;
    _client = null;
    await _closeClient(client);
    _players.clear();
    _latestGameStates.clear();
    _acceptedMatches.clear();
    _partnerId = '';
    _activeMatch = null;
    _roomCode = '';
    _playerId = '';
    _debugError = null;
    _localPlayerJoined = false;
    _phase = RoomConnectionPhase.idle;
    notifyListeners();
  }

  Future<void> _publishPresence(
    MqttClient client, {
    required bool online,
  }) async {
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      return;
    }
    final builder = MqttClientPayloadBuilder()
      ..addUTF8String(_presencePayload(online: online));
    final payload = builder.payload;
    if (payload == null) return;
    client.publishMessage(
      _playerTopic,
      MqttQos.atLeastOnce,
      payload,
      retain: true,
    );
  }

  void _publishJson(
    String topic,
    Map<String, dynamic> data, {
    required bool retain,
    bool throwIfOffline = true,
  }) {
    final client = _client;
    if (client?.connectionStatus?.state != MqttConnectionState.connected) {
      if (throwIfOffline) {
        throw StateError('The MQTT connection is not available.');
      }
      return;
    }
    final builder = MqttClientPayloadBuilder()..addUTF8String(jsonEncode(data));
    final payload = builder.payload;
    if (payload == null) return;
    client!.publishMessage(topic, MqttQos.atLeastOnce, payload, retain: retain);
  }

  String _presencePayload({required bool online}) => jsonEncode({
    'id': _playerId,
    'name': 'Player',
    'online': online,
    'ready': false,
    'joinedAt': DateTime.now().millisecondsSinceEpoch,
  });

  String get _roomTopic => '$_topicPrefix/$_roomCode';
  String get _playerTopic => '$_roomTopic/players/$_playerId/presence';

  String _randomId(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(
      length,
      (_) => chars[_random.nextInt(chars.length)],
    ).join();
  }

  Future<void> _closeClient(MqttClient? client) async {
    await _updatesSubscription?.cancel();
    _updatesSubscription = null;
    if (client == null) return;

    if (client.connectionStatus?.state == MqttConnectionState.connected) {
      await _publishPresence(client, online: false);
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    client.disconnect();
  }
}
