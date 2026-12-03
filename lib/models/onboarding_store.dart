import 'database_service.dart';

class PairingDetails {
  const PairingDetails({
    required this.roomCode,
    required this.playerId,
    required this.partnerId,
    required this.partnerName,
  });

  final String roomCode;
  final String playerId;
  final String partnerId;
  final String partnerName;
}

class OnboardingStore {
  OnboardingStore._();

  static const _table = 'bee_app_state';

  static Future<bool> hasCompletedPairing() async =>
      await loadPairing() != null;

  static Future<PairingDetails?> loadPairing() async {
    await _ensureTable();
    final rows = await DatabaseService.query(_table);
    final values = <String, String>{
      for (final row in rows)
        row['key'].toString(): row['value'].toString(),
    };
    if (values['pairing_complete'] != 'true') return null;

    final roomCode = values['pairing_room_code'];
    final playerId = values['pairing_player_id'];
    final partnerId = values['pairing_partner_id'];
    if (roomCode == null || playerId == null || partnerId == null) return null;

    return PairingDetails(
      roomCode: roomCode,
      playerId: playerId,
      partnerId: partnerId,
      partnerName: values['pairing_partner_name'] ?? 'Player',
    );
  }

  static Future<void> savePairing(PairingDetails pairing) async {
    await _ensureTable();
    final database = await DatabaseService.database;
    final values = <String, String>{
      'pairing_complete': 'true',
      'pairing_room_code': pairing.roomCode,
      'pairing_player_id': pairing.playerId,
      'pairing_partner_id': pairing.partnerId,
      'pairing_partner_name': pairing.partnerName,
    };

    await database.transaction((transaction) async {
      for (final entry in values.entries) {
        await transaction.rawInsert(
          'INSERT OR REPLACE INTO $_table (key, value) VALUES (?, ?)',
          [entry.key, entry.value],
        );
      }
    });
  }

  static Future<void> _ensureTable() => DatabaseService.execute(
    'CREATE TABLE IF NOT EXISTS $_table ('
    'key TEXT PRIMARY KEY, value TEXT NOT NULL)',
  );
}
