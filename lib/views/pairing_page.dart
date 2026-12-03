import 'dart:async';

import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, FilteringTextInputFormatter;
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/i18n.dart';
import '../models/onboarding_store.dart';
import '../services/room_connection_service.dart';

class PairingPage extends StatefulWidget {
  const PairingPage({super.key, required this.onPaired});

  final Future<void> Function(PairingDetails pairing) onPaired;

  @override
  State<PairingPage> createState() => _PairingPageState();
}

class _PairingPageState extends State<PairingPage> {
  final _codeController = TextEditingController();
  late final RoomConnectionService _connection;
  bool _savingPairing = false;
  bool _pairingSaved = false;
  bool _invalidCode = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _connection = RoomConnectionService.instance
      ..addListener(_handleConnectionChange);
  }

  @override
  void dispose() {
    _connection.removeListener(_handleConnectionChange);
    _codeController.dispose();
    super.dispose();
  }

  void _handleConnectionChange() {
    if (!mounted) return;
    setState(() {});
    if (_connection.phase == RoomConnectionPhase.paired &&
        !_savingPairing &&
        !_pairingSaved) {
      unawaited(_savePairing());
    }
  }

  Future<void> _savePairing() async {
    final partner = _connection.partner;
    if (partner == null) return;

    setState(() {
      _savingPairing = true;
      _saveError = null;
    });
    try {
      await widget.onPaired(
        PairingDetails(
          roomCode: _connection.roomCode,
          playerId: _connection.playerId,
          partnerId: partner.id,
          partnerName: partner.name,
        ),
      );
      _pairingSaved = true;
    } catch (error, stackTrace) {
      debugPrint('Could not save the completed pairing: $error\n$stackTrace');
      if (mounted) {
        setState(() {
          _saveError = error.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _savingPairing = false;
        });
      }
    }
  }

  Future<void> _createRoom() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _invalidCode = false;
      _saveError = null;
    });
    await _connection.createRoom();
  }

  Future<void> _joinRoom() async {
    FocusScope.of(context).unfocus();
    final code = _codeController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      setState(() => _invalidCode = true);
      return;
    }
    setState(() {
      _invalidCode = false;
      _saveError = null;
    });
    await _connection.joinRoom(code);
  }

  Future<void> _copyRoomCode() async {
    await Clipboard.setData(ClipboardData(text: _connection.roomCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('pairing.code_copied'.tr)));
  }

  Future<void> _resetConnection() async {
    _codeController.clear();
    _pairingSaved = false;
    _saveError = null;
    await _connection.reset();
  }

  @override
  Widget build(BuildContext context) {
    final phase = _connection.phase;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _brandHeader(),
                    const SizedBox(height: 30),
                    Text(
                      'pairing.heading'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.blackColor,
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'pairing.description'.tr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.gray75Color,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 28),
                    switch (phase) {
                      RoomConnectionPhase.idle => _roomForm(),
                      RoomConnectionPhase.connecting ||
                      RoomConnectionPhase.waitingForPartner => _waitingPanel(),
                      RoomConnectionPhase.paired => _pairedPanel(),
                      RoomConnectionPhase.roomFull ||
                      RoomConnectionPhase.failed => _errorPanel(),
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brandHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border.all(color: AppColors.blackColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.blackColor,
            offset: Offset(6, 6),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.lightYellow,
              border: Border.all(color: AppColors.blackColor, width: 2),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: AppColors.darkRed,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Bee2Gether',
            style: TextStyle(
              color: AppColors.blackColor,
              fontSize: 25,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _roomForm() {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _actionButton(
            label: 'pairing.create_room'.tr,
            color: AppColors.yellowColor,
            onPressed: _createRoom,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Divider(color: AppColors.gray25Color, thickness: 2),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'pairing.or_join'.tr,
                  style: const TextStyle(
                    color: AppColors.gray75Color,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const Expanded(
                child: Divider(color: AppColors.gray25Color, thickness: 2),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'pairing.partner_code_label'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.blackColor,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.blackColor,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 8,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AppColors.whiteColor,
              hintText: '000000',
              hintStyle: const TextStyle(color: AppColors.gray25Color),
              errorText: _invalidCode ? 'pairing.invalid_code'.tr : null,
              enabledBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: AppColors.blackColor, width: 3),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: AppColors.darkBlue, width: 3),
              ),
              errorBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: AppColors.darkRed, width: 3),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: AppColors.darkRed, width: 3),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _actionButton(
            label: 'pairing.join_room'.tr,
            color: AppColors.lightBlue,
            onPressed: _joinRoom,
          ),
        ],
      ),
    );
  }

  Widget _waitingPanel() {
    final isConnecting = _connection.phase == RoomConnectionPhase.connecting;
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            (isConnecting ? 'pairing.connecting' : 'pairing.waiting_partner')
                .tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.blackColor,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.lightYellow,
              border: Border.all(color: AppColors.blackColor, width: 3),
            ),
            child: Text(
              _connection.roomCode,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.blackColor,
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: 8,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _actionButton(
            label: 'pairing.copy_room_code'.tr,
            color: AppColors.whiteColor,
            onPressed: _copyRoomCode,
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              border: Border.all(color: AppColors.blackColor, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.blackColor,
                  offset: Offset(4, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: const SizedBox(
              height: 14,
              child: LinearProgressIndicator(
                value: null,
                color: AppColors.primaryColor,
                backgroundColor: AppColors.gray25Color,
              ),
            ),
          ),
          const SizedBox(height: 22),
          _actionButton(
            label: 'common.cancel'.tr,
            color: AppColors.lightRed,
            onPressed: _resetConnection,
          ),
        ],
      ),
    );
  }

  Widget _pairedPanel() {
    final saveFailed = _saveError != null;
    return _panel(
      child: Column(
        children: [
          Icon(
            saveFailed ? Icons.warning_rounded : Icons.check_circle_rounded,
            size: 58,
            color: saveFailed ? AppColors.darkRed : AppColors.darkGreen,
          ),
          const SizedBox(height: 12),
          Text(
            saveFailed ? 'pairing.save_failed'.tr : 'pairing.connected'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.blackColor,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (_savingPairing) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(
              value: null,
              color: AppColors.primaryColor,
              backgroundColor: AppColors.gray25Color,
            ),
          ],
          if (saveFailed) ...[
            const SizedBox(height: 18),
            _actionButton(
              label: 'common.try_again'.tr,
              color: AppColors.yellowColor,
              onPressed: _savePairing,
            ),
          ],
        ],
      ),
    );
  }

  Widget _errorPanel() {
    final isFull = _connection.phase == RoomConnectionPhase.roomFull;
    return _panel(
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 52,
            color: AppColors.darkRed,
          ),
          const SizedBox(height: 12),
          Text(
            isFull ? 'pairing.room_full'.tr : 'pairing.connection_failed'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.blackColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isFull
                ? 'pairing.room_full_help'.tr
                : 'pairing.connection_failed_help'.tr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.gray75Color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          _actionButton(
            label: 'common.back'.tr,
            color: AppColors.yellowColor,
            onPressed: _resetConnection,
          ),
        ],
      ),
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border.all(color: AppColors.blackColor, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.blackColor,
            offset: Offset(7, 7),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required Future<void> Function() onPressed,
  }) {
    return Material(
      color: AppColors.transparentColor,
      child: InkWell(
        onTap: () => unawaited(onPressed()),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: AppColors.blackColor, width: 3),
            boxShadow: const [
              BoxShadow(
                color: AppColors.blackColor,
                offset: Offset(4, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.blackColor,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
