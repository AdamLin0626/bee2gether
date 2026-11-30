import 'package:flutter/material.dart';

// styles
import '/core/theme/app_colors.dart';

class SettingsFrame extends StatefulWidget {
  const SettingsFrame({super.key});

  @override
  State<SettingsFrame> createState() => _SettingsFrameState();
}

class _SettingsFrameState extends State<SettingsFrame> {
  bool _switchValue = true;
  bool _checkboxValue = false;

  String _dropdownValue = 'zh_TW';
  bool _isDropdownOpen = false;

  String _popupValue = 'Medium';

  double _sliderValue = 0.65;

  String _segmentedValue = 'Daily';

  final Set<String> _selectedChips = {
    'Sound',
    'Vibration',
  };

  static const Color _cOrange = Color(0xFFFF7A00);
  static const Color _cYellow = Color(0xFFFFB703);
  static const Color _cGreen = Color(0xFF06D6A0);
  static const Color _cRed = Color(0xFFFF5D8F);
  static const Color _cBlue = Color(0xFF4CC9F0);

  static final Color _inkColor = AppColors.gray75Color;
  static final Color _bgColor = AppColors.backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          120,
        ),
        children: [
          _buildHeader(),

          const SizedBox(height: 20),

          /// Switch
          _MaximalSettingCard(
            title: 'Switch',
            subtitle:
                'Toggle boolean state (${_switchValue ? "ON" : "OFF"})',
            accentColor: _cOrange,
            trailing: GestureDetector(
              onTap: () {
                setState(() {
                  _switchValue = !_switchValue;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 60,
                height: 34,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color:
                      _switchValue ? _cOrange : _bgColor,
                  borderRadius:
                      BorderRadius.circular(999),
                  border: Border.all(
                    color: _inkColor,
                    width: 2,
                  ),
                ),
                child: AnimatedAlign(
                  duration:
                      const Duration(milliseconds: 200),
                  alignment: _switchValue
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _switchValue
                          ? _bgColor
                          : _inkColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),

          /// Checkbox
          _MaximalSettingCard(
            title: 'Checkbox',
            subtitle:
                'Boolean check mark (${_checkboxValue ? "Checked" : "Unchecked"})',
            accentColor: _cYellow,
            trailing: GestureDetector(
              onTap: () {
                setState(() {
                  _checkboxValue = !_checkboxValue;
                });
              },
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _checkboxValue
                      ? _cYellow
                      : _bgColor,
                  borderRadius:
                      BorderRadius.circular(10),
                  border: Border.all(
                    color: _inkColor,
                    width: 2,
                  ),
                ),
                child: _checkboxValue
                    ? Center(
                        child: Text(
                          '✓',
                          style: TextStyle(
                            color: _inkColor,
                            fontWeight:
                                FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),

          /// Dropdown
          _MaximalSettingCard(
            title: 'DropdownButton',
            subtitle:
                'Select one item from dropdown list',
            accentColor: _cGreen,
            trailing: GestureDetector(
              onTap: () {
                setState(() {
                  _isDropdownOpen =
                      !_isDropdownOpen;
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _cGreen,
                  borderRadius:
                      BorderRadius.circular(12),
                  border: Border.all(
                    color: _inkColor,
                    width: 2,
                  ),
                ),
                child: Text(
                  '$_dropdownValue ${_isDropdownOpen ? "▲" : "▼"}',
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            bottomChild: _isDropdownOpen
                ? Container(
                    margin:
                        const EdgeInsets.only(
                      top: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(
                              12),
                      border: Border.all(
                        color: _inkColor,
                      ),
                    ),
                    child: Column(
                      children: [
                        'zh_TW',
                        'jp',
                        'en',
                      ].map((lang) {
                        return ListTile(
                          title: Text(lang),
                          onTap: () {
                            setState(() {
                              _dropdownValue =
                                  lang;
                              _isDropdownOpen =
                                  false;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  )
                : null,
          ),

          /// Popup
          _MaximalSettingCard(
            title: 'PopupMenuButton',
            subtitle:
                'Current : $_popupValue',
            accentColor: _cRed,
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                setState(() {
                  _popupValue = value;
                });
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'Low',
                  child: Text('Low'),
                ),
                PopupMenuItem(
                  value: 'Medium',
                  child: Text('Medium'),
                ),
                PopupMenuItem(
                  value: 'High',
                  child: Text('High'),
                ),
              ],
              child: Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _cRed,
                  borderRadius:
                      BorderRadius.circular(
                    999,
                  ),
                ),
                child: Text(
                  _popupValue,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          /// Slider
          _MaximalSettingCard(
            title: 'Slider',
            subtitle:
                '${(_sliderValue * 100).toInt()}%',
            accentColor: _cBlue,
            bottomChild: Slider(
              value: _sliderValue,
              onChanged: (value) {
                setState(() {
                  _sliderValue = value;
                });
              },
            ),
          ),

          /// Segmented
          _MaximalSettingCard(
            title: 'Segmented',
            subtitle: _segmentedValue,
            accentColor: _cOrange,
            bottomChild: Wrap(
              spacing: 8,
              children: [
                'Daily',
                'Weekly',
                'Monthly',
              ].map((item) {
                final selected =
                    item == _segmentedValue;

                return ChoiceChip(
                  label: Text(item),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _segmentedValue =
                          item;
                    });
                  },
                );
              }).toList(),
            ),
          ),

          /// Chips
          _MaximalSettingCard(
            title: 'Filter Chips',
            subtitle:
                _selectedChips.join(', '),
            accentColor: _cGreen,
            bottomChild: Wrap(
              spacing: 8,
              children: [
                'Sound',
                'Vibration',
                'Notification',
                'Email'
              ].map((item) {
                return FilterChip(
                  label: Text(item),
                  selected:
                      _selectedChips
                          .contains(item),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedChips
                            .add(item);
                      } else {
                        _selectedChips
                            .remove(item);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return const Text(
      'Settings',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _MaximalSettingCard
    extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accentColor;
  final Widget? trailing;
  final Widget? bottomChild;

  const _MaximalSettingCard({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    this.trailing,
    this.bottomChild,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:
          const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: accentColor,
          width: 3,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius:
                      BorderRadius.circular(
                    999,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Text(
                      title,
                      style:
                          const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    Text(subtitle),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!,
            ],
          ),
          if (bottomChild != null)
            Padding(
              padding:
                  const EdgeInsets.only(
                top: 12,
              ),
              child: bottomChild!,
            ),
        ],
      ),
    );
  }
}