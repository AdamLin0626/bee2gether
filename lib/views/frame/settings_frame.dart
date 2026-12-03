import 'package:material_ui/material_ui.dart';

import '../../models/app_settng.dart';
import '../../models/get_app_settings.dart';
import '../../models/i18n.dart';

// styles
import '/core/theme/app_colors.dart';
import '/core/theme/text_styles.dart';

class SettingsFrame extends StatefulWidget {
  const SettingsFrame({super.key});

  @override
  State<SettingsFrame> createState() => _SettingsFrameState();
}

class _SettingsFrameState extends State<SettingsFrame> {
  final Map<String, TextEditingController> _controllers = {};
  final Set<String> _savingKeys = {};

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(AppSetting setting) {
    return _controllers.putIfAbsent(
      setting.name,
      () => TextEditingController(text: setting.value?.toString() ?? ''),
    );
  }

  Future<void> _saveSetting(AppSetting setting, Object? value) async {
    if (_savingKeys.contains(setting.name)) return;

    setState(() => _savingKeys.add(setting.name));
    try {
      await AppSettings.setValue(setting.name, value);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'settings.saved'.trWith(
              params: {'name': _displayName(setting.name)},
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'settings.save_failed'.trWith(
              params: {'name': _displayName(setting.name)},
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _savingKeys.remove(setting.name));
    }
  }

  Widget neoBox({required Widget child, Color color = Colors.white}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: Colors.black, width: 3),
        boxShadow: const [
          BoxShadow(color: Colors.black, offset: Offset(6, 6), blurRadius: 0),
        ],
      ),
      child: child,
    );
  }

  Widget title(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppTextStyles.mainTitle),
    );
  }

  String _displayName(String name) {
    return switch (name) {
      'A_name' => 'settings.person_a'.tr,
      'B_name' => 'settings.person_b'.tr,
      'language' => 'settings.language'.tr,
      _ => 'settings.$name'.tr,
    };
  }

  Widget _settingControl(AppSetting setting) {
    switch (setting.type) {
      case SettingType.editText:
        final controller = _controllerFor(setting);
        final isSaving = _savingKeys.contains(setting.name);
        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (value) => _saveSetting(setting, value),
                decoration: InputDecoration(
                  hintText: 'settings.enter_value'.trWith(
                    params: {'name': _displayName(setting.name)},
                  ),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(width: 3, color: Colors.black),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () => _saveSetting(setting, controller.text),
              child: Text((isSaving ? 'common.saving' : 'common.save').tr),
            ),
          ],
        );
      case SettingType.switchControl:
        final value = setting.value as bool? ?? false;
        return Row(
          children: [
            Expanded(child: Text((value ? 'common.on' : 'common.off').tr)),
            Switch(
              value: value,
              onChanged: (nextValue) => _saveSetting(setting, nextValue),
            ),
          ],
        );
      case SettingType.dropdown:
        final options = setting.option ?? const <String>[];
        if (options.isEmpty) return Text('settings.no_options'.tr);

        final currentValue = setting.value?.toString();
        final selectedValue = options.contains(currentValue)
            ? currentValue
            : null;
        return DropdownButtonFormField<String>(
          initialValue: selectedValue,
          decoration: const InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: BorderSide(width: 3, color: Colors.black),
            ),
          ),
          items: options
              .map(
                (option) => DropdownMenuItem<String>(
                  value: option,
                  child: Text('settings.language.$option'.tr),
                ),
              )
              .toList(),
          onChanged: (nextValue) {
            if (nextValue != null) _saveSetting(setting, nextValue);
          },
        );
    }
  }

  Widget _settingEditor(AppSetting setting) {
    return neoBox(
      color: AppColors.backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title(_displayName(setting.name)), _settingControl(setting)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingStore.settings;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title('settings.general'.tr),
          if (settings.isEmpty)
            neoBox(child: Text('settings.empty'.tr))
          else
            for (final setting in settings) _settingEditor(setting),
        ],
      ),
    );
  }
}
