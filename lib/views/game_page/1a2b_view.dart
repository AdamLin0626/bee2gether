import 'package:material_ui/material_ui.dart';

// import 'package:bee2gether/core/i18n/i18n.dart';
import '../../models/database_service.dart';

// styles
import 'package:flutter_svg/flutter_svg.dart';

// import '../../core/theme/app_shapes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/icon_msgr.dart';

class A1B2View extends StatelessWidget {
  /// 目前輸入的數字陣列或字串，例如 ['1', '2', '', ''] 或 "12"
  final String currentGuess;

  /// 幾位數猜數字（預設 4 位）
  final int digitLength;

  /// 歷史猜測紀錄（選填，用於顯示列表）
  final List<({String guess, String result})> history;

  /// 是否禁用輸入（例如遊戲結束或輪到對手時）
  final bool disabled;

  final ValueChanged<String>? onSubmit;
  final ValueChanged<String>? onDigit;
  final VoidCallback? onClear;
  final VoidCallback? onBackspace;
  final VoidCallback? onInput;

  const A1B2View({
    super.key,
    required this.currentGuess,
    this.digitLength = 4,
    this.history = const [],
    this.disabled = false,
    this.onSubmit,
    this.onDigit,
    this.onClear,
    this.onBackspace,
    this.onInput,
  });

  @override
  Widget build(BuildContext context) {
    final canSubmit = !disabled && currentGuess.length == digitLength;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. 猜測紀錄列表
        if (history.isNotEmpty)
          SizedBox(
            height: 160,
            child: ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) {
                final item = history[index];
                return ListTile(
                  dense: true,
                  leading: Text('#${index + 1}'),
                  title: Text(
                    item.guess,
                    style: AppTextStyles.content.copyWith(
                      color: AppColors.gray75Color,
                      letterSpacing: 4,
                    ),
                  ),
                  trailing: Chip(label: Text(item.result)),
                );
              },
            ),
          ),

        const SizedBox(height: 12),

        // 2. 對應原本 updateGuessSlots(state)：數字輸入格
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(digitLength, (index) {
            final char = index < currentGuess.length ? currentGuess[index] : '';
            return Container(
              width: 48,
              height: 56,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(
                  color: char.isNotEmpty
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade400,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                char,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            );
          }),
        ),

        const SizedBox(height: 16),

        // 3. 對應原本 handleKeypadClick & handleFormSubmit：數字鍵盤與送出
        _buildKeypad(canSubmit),
      ],
    );
  }

  Widget _buildKeypad(bool canSubmit) {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['clear', '0', 'delete'],
    ];

    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((key) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SizedBox(
                    width: 72,
                    height: 48,
                    child: _buildKeyButton(key),
                  ),
                );
              }).toList(),
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: 232,
          height: 48,
          child: FilledButton(
            onPressed: canSubmit ? () => onSubmit?.call(currentGuess) : null,
            child: const Text('送出猜測'),
          ),
        ),
      ],
    );
  }

  Widget _buildKeyButton(String key) {
    if (key == 'clear') {
      return OutlinedButton(
        onPressed: disabled
            ? null
            : () {
                onClear?.call();
                onInput?.call();
              },
        child: const Text('清除'),
      );
    }

    if (key == 'delete') {
      return OutlinedButton(
        onPressed: disabled
            ? null
            : () {
                onBackspace?.call();
                onInput?.call();
              },
        child: const Icon(Icons.backspace_outlined, size: 20),
      );
    }

    // 防止重複輸入相同數字（純 UI 視覺禁用，也可由外部傳入 disabledDigits 控制）
    final isUsed = currentGuess.contains(key);

    return ElevatedButton(
      onPressed: (disabled || isUsed)
          ? null
          : () {
              onDigit?.call(key);
              onInput?.call();
            },
      child: Text(key, style: const TextStyle(fontSize: 20)),
    );
  }
}