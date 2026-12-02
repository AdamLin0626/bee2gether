import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../../models/i18n.dart';
import '/core/theme/app_colors.dart';

// ==================================================
// MODEL｜資料與日曆計算邏輯
// ==================================================

class DiaryDayDetail {
  final DateTime date;
  final int loveDaysCount;

  const DiaryDayDetail({
    required this.date,
    required this.loveDaysCount,
  });

  String get formattedDateTitle {
    const weekdays = ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'];
    final weekdayText = weekdays[date.weekday - 1];
    return '${date.month}月 ${date.day}日 $weekdayText';
  }
}

class DiaryCalendarModel {
  static final DateTime relationshipStartDate = DateTime(2025, 3, 28);
  static const List<int> availableYears = [2023, 2024, 2025, 2026, 2027, 2028, 2029];

  final int year;
  final int month;
  final int? selectedDay;

  const DiaryCalendarModel({
    required this.year,
    required this.month,
    this.selectedDay,
  });

  /// 當月總天數（自動處理閏年與 28/29/30/31 天）
  int get totalDaysInMonth => DateTime(year, month + 1, 0).day;

  /// 週日為第 0 欄時，1 號前面需要空幾格（週日=0 ... 週六=6）
  int get leadingEmptyDays => DateTime(year, month, 1).weekday % 7;

  DiaryDayDetail detailForDay(int day) {
    final target = DateTime(year, month, day);
    final diffDays = target.difference(relationshipStartDate).inDays + 1;
    return DiaryDayDetail(
      date: target,
      loveDaysCount: diffDays > 0 ? diffDays : 1,
    );
  }

  DiaryCalendarModel copyWith({
    int? year,
    int? month,
    int? selectedDay,
    bool clearSelectedDay = false,
  }) {
    return DiaryCalendarModel(
      year: year ?? this.year,
      month: month ?? this.month,
      selectedDay: clearSelectedDay ? null : (selectedDay ?? this.selectedDay),
    );
  }
}

// ==================================================
// CONTROLLER｜狀態與互動流程控制
// ==================================================

class DiarysController extends ChangeNotifier {
  DiaryCalendarModel _model;

  DiarysController({
    int initialYear = 2026,
    int initialMonth = 12,
  }) : _model = DiaryCalendarModel(year: initialYear, month: initialMonth);

  DiaryCalendarModel get model => _model;

  /// 點擊「12月的我們」或箭頭：開啟年月滾輪選擇器
  Future<void> openMonthPicker(BuildContext context) async {
    int tempYear = _model.year;
    int tempMonth = _model.month;

    final initialYearIndex = DiaryCalendarModel.availableYears
        .indexOf(tempYear)
        .clamp(0, DiaryCalendarModel.availableYears.length - 1);
    final initialMonthIndex = (tempMonth - 1).clamp(0, 11);

    final yearController = FixedExtentScrollController(initialItem: initialYearIndex);
    final monthController = FixedExtentScrollController(initialItem: initialMonthIndex);

    final result = await showModalBottomSheet<({int year, int month})>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _MonthYearPickerSheet(
          years: DiaryCalendarModel.availableYears,
          yearController: yearController,
          monthController: monthController,
          initialYear: tempYear,
          initialMonth: tempMonth,
          onConfirm: (selectedYear, selectedMonth) {
            Navigator.of(sheetContext).pop((year: selectedYear, month: selectedMonth));
          },
        );
      },
    );

    yearController.dispose();
    monthController.dispose();

    if (result != null) {
      _model = _model.copyWith(
        year: result.year,
        month: result.month,
        clearSelectedDay: true,
      );
      notifyListeners();
    }
  }

  /// 點擊日期圓圈：選取日期並彈出當日行程面板
  Future<void> onDateCircleTap(BuildContext context, int day) async {
    _model = _model.copyWith(selectedDay: day);
    notifyListeners();

    final detail = _model.detailForDay(day);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _DayScheduleBottomSheet(
          detail: detail,
          onAddScheduleTap: () {
            Navigator.of(sheetContext).pop();
            // TODO: 接上新增行程表單或頁面
          },
        );
      },
    );
  }
}

// ==================================================
// VIEW｜純 Frame 畫面（由 HomeView 負責切頁與 NavBar）
// ==================================================

class DiarysFrame extends StatefulWidget {
  const DiarysFrame({super.key});

  @override
  State<DiarysFrame> createState() => _DiarysFrameState();
}

class _DiarysFrameState extends State<DiarysFrame> {
  late final DiarysController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DiarysController(initialYear: 2026, initialMonth: 12);
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.transparentColor,
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: [
          _buildTopHeader(),
          _buildMonthSelector(context),
          _buildActionCards(),
          Expanded(
            child: _buildCalendarSection(context),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // 1. Top Header｜頂部標題列
  // ==================================================

  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 14,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'diary'.tr,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
              color: AppColors.blackColor,
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                border: Border.all(
                  color: AppColors.gray25Color,
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.settings_outlined,
                color: AppColors.blackColor,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // 2. Month Selector｜年份與月份標題區（點擊可開啟選擇器）
  // ==================================================

  Widget _buildMonthSelector(BuildContext context) {
    final model = _controller.model;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.blackColor,
                  border: Border.all(
                    color: AppColors.gray25Color,
                    width: 1,
                  ),
                ),
                child: Text(
                  '${model.year}',
                  style: const TextStyle(
                    color: AppColors.darkYellow,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _controller.openMonthPicker(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${model.month}月的我們',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: AppColors.blackColor,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.darkYellow,
                        border: Border.all(
                          color: AppColors.gray25Color,
                          width: 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.blackColor,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================================================
  // 3. Action Cards｜願望清單與紀念日
  // ==================================================

  Widget _buildActionCards() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 6,
      ),
      child: Row(
        children: [
          Expanded(
            child: _BauhausFeatureCard(
              title: '願望清單',
              accentColor: AppColors.darkRed,
              icon: Icons.favorite,
              isCircleIconBg: true,
              onTap: () {},
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _BauhausFeatureCard(
              title: '紀念日',
              accentColor: AppColors.darkBlue,
              icon: Icons.cake,
              isCircleIconBg: false,
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }

  // ==================================================
  // 4. Calendar｜日曆區塊（依年月自動計算天數與星期）
  // ==================================================

  Widget _buildCalendarSection(BuildContext context) {
    const List<String> weekDays = [
      '週日',
      '週一',
      '週二',
      '週三',
      '週四',
      '週五',
      '週六',
    ];

    final model = _controller.model;
    final int leadingEmptyDays = model.leadingEmptyDays;
    final int totalDaysInMonth = model.totalDaysInMonth;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: List.generate(7, (index) {
                final bool isSunday = index == 0;

                return Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Center(
                      child: Text(
                        weekDays[index],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: isSunday
                              ? AppColors.darkRed
                              : AppColors.blackColor,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 84),
              physics: const BouncingScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 0.72,
                crossAxisSpacing: 6,
                mainAxisSpacing: 8,
              ),
              itemCount: leadingEmptyDays + totalDaysInMonth,
              itemBuilder: (context, index) {
                if (index < leadingEmptyDays) {
                  return const SizedBox.shrink();
                }

                final int day = index - leadingEmptyDays + 1;
                final bool isSunday = index % 7 == 0;
                final bool isSelected = model.selectedDay == day;

                return Column(
                  children: [
                    Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: isSunday
                            ? AppColors.darkRed
                            : AppColors.blackColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _controller.onDateCircleTap(context, day),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.darkYellow
                                  : AppColors.whiteColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.gray25Color,
                                width: 1,
                              ),
                            ),
                            child: isSelected
                                ? Center(
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      color: AppColors.darkRed,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================
// BOTTOM SHEETS｜年月滾輪選擇器 & 當日行程面板
// ==================================================

class _MonthYearPickerSheet extends StatefulWidget {
  final List<int> years;
  final FixedExtentScrollController yearController;
  final FixedExtentScrollController monthController;
  final int initialYear;
  final int initialMonth;
  final void Function(int year, int month) onConfirm;

  const _MonthYearPickerSheet({
    required this.years,
    required this.yearController,
    required this.monthController,
    required this.initialYear,
    required this.initialMonth,
    required this.onConfirm,
  });

  @override
  State<_MonthYearPickerSheet> createState() => _MonthYearPickerSheetState();
}

class _MonthYearPickerSheetState extends State<_MonthYearPickerSheet> {
  late int _currentYear;
  late int _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentYear = widget.initialYear;
    _currentMonth = widget.initialMonth;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.gray25Color, width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.gray25Color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 210,
            child: Row(
              children: [
                Expanded(
                  child: CupertinoPicker(
                    scrollController: widget.yearController,
                    itemExtent: 40,
                    onSelectedItemChanged: (idx) {
                      setState(() {
                        _currentYear = widget.years[idx];
                      });
                    },
                    children: widget.years.map((y) {
                      final isSelected = y == _currentYear;
                      return Center(
                        child: Text(
                          '$y',
                          style: TextStyle(
                            fontSize: isSelected ? 20 : 17,
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.blackColor
                                : AppColors.blackColor.withValues(alpha: 0.45),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Expanded(
                  child: CupertinoPicker(
                    scrollController: widget.monthController,
                    itemExtent: 40,
                    onSelectedItemChanged: (idx) {
                      setState(() {
                        _currentMonth = idx + 1;
                      });
                    },
                    children: List.generate(12, (idx) {
                      final m = idx + 1;
                      final isSelected = m == _currentMonth;
                      return Center(
                        child: Text(
                          '$m月',
                          style: TextStyle(
                            fontSize: isSelected ? 20 : 17,
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                            color: isSelected
                                ? AppColors.blackColor
                                : AppColors.blackColor.withValues(alpha: 0.45),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: GestureDetector(
              onTap: () => widget.onConfirm(_currentYear, _currentMonth),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.darkYellow,
                  border: Border.all(color: AppColors.gray25Color, width: 1),
                ),
                alignment: Alignment.center,
                child: const Text(
                  '選擇',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.blackColor,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayScheduleBottomSheet extends StatelessWidget {
  final DiaryDayDetail detail;
  final VoidCallback onAddScheduleTap;

  const _DayScheduleBottomSheet({
    required this.detail,
    required this.onAddScheduleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 280),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.gray25Color, width: 1),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray25Color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            detail.formattedDateTitle,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.blackColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '相愛的 第 ${detail.loveDaysCount}天',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.blackColor.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onAddScheduleTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.gray25Color,
                        width: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '試著新增一個新的行程吧！',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blackColor.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
        ],
      ),
    );
  }
}

// ==================================================
// Bauhaus Feature Card｜包浩斯功能卡片
// ==================================================

class _BauhausFeatureCard extends StatelessWidget {
  final String title;
  final Color accentColor;
  final IconData icon;
  final bool isCircleIconBg;
  final VoidCallback onTap;

  const _BauhausFeatureCard({
    required this.title,
    required this.accentColor,
    required this.icon,
    required this.isCircleIconBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 62,
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          border: Border.all(
            color: AppColors.gray25Color,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: double.infinity,
              decoration: BoxDecoration(
                color: accentColor,
                border: Border.all(
                  color: AppColors.gray25Color,
                  width: 1,
                ),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    shape: isCircleIconBg
                        ? BoxShape.circle
                        : BoxShape.rectangle,
                    border: Border.all(
                      color: AppColors.gray25Color,
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: AppColors.blackColor,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: AppColors.blackColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}