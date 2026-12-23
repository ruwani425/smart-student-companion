import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Date formatting options used by the app's local storage models.
enum PickerDateFormat {
  /// Numeric `MM/dd/yyyy` format (e.g., `12/21/2026`).
  slashNumeric,

  /// Abbreviated month `MMM d, yyyy` format (e.g., `Dec 22, 2026`).
  shortMonth,
}

/// Shared parsing and formatting helpers for date and 12-hour AM/PM time fields.
class DateTimePickerHelper {
  DateTimePickerHelper._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats a [TimeOfDay] in zero-padded 12-hour `hh:mm AM/PM` format.
  static String formatTime12Hour(TimeOfDay time) {
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final h = hour12.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

  /// Parses `hh:mm AM/PM` or 24-hour `HH:mm` strings into a [TimeOfDay].
  static TimeOfDay parseTimeOfDay(
    String raw, {
    TimeOfDay fallback = const TimeOfDay(hour: 9, minute: 0),
  }) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$',
      caseSensitive: false,
    ).firstMatch(raw.trim());
    if (match == null) return fallback;

    var hour = int.tryParse(match.group(1)!) ?? fallback.hour;
    final minute = int.tryParse(match.group(2)!) ?? fallback.minute;
    final meridiem = match.group(3)?.toUpperCase();

    if (meridiem == 'PM' && hour < 12) {
      hour += 12;
    } else if (meridiem == 'AM' && hour == 12) {
      hour = 0;
    }
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return fallback;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// Formats a [DateTime] according to [format].
  static String formatDate(DateTime date, PickerDateFormat format) {
    switch (format) {
      case PickerDateFormat.slashNumeric:
        final mm = date.month.toString().padLeft(2, '0');
        final dd = date.day.toString().padLeft(2, '0');
        return '$mm/$dd/${date.year}';
      case PickerDateFormat.shortMonth:
        final mon = _months[date.month - 1];
        return '$mon ${date.day}, ${date.year}';
    }
  }

  /// Parses `MM/dd/yyyy` or `MMM d, yyyy` strings into a [DateTime].
  static DateTime parseDate(String raw, {DateTime? fallback}) {
    final defaultDate = fallback ?? DateTime(2026, 12, 21);
    final trimmed = raw.trim();

    final slashParts = trimmed.split('/');
    if (slashParts.length == 3) {
      final m = int.tryParse(slashParts[0]);
      final d = int.tryParse(slashParts[1]);
      final y = int.tryParse(slashParts[2]);
      if (m != null && d != null && y != null && m >= 1 && m <= 12) {
        return DateTime(y, m, d.clamp(1, 31));
      }
    }

    final monthMatch = RegExp(
      r'^([A-Za-z]{3})\s+(\d{1,2}),\s*(\d{4})$',
    ).firstMatch(trimmed);
    if (monthMatch != null) {
      final monthIdx = _months.indexWhere(
        (m) => m.toLowerCase() == monthMatch.group(1)!.toLowerCase(),
      );
      final day = int.tryParse(monthMatch.group(2)!);
      final year = int.tryParse(monthMatch.group(3)!);
      if (monthIdx != -1 && day != null && year != null) {
        return DateTime(year, monthIdx + 1, day.clamp(1, 31));
      }
    }

    return defaultDate;
  }
}

/// Opens a themed Material date picker and updates [controller] with the chosen date.
Future<void> pickDateIntoController({
  required BuildContext context,
  required TextEditingController controller,
  PickerDateFormat format = PickerDateFormat.slashNumeric,
}) async {
  final initialDate = DateTimePickerHelper.parseDate(controller.text);
  final isDark = context.isDark;

  final picked = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(2024, 1, 1),
    lastDate: DateTime(2030, 12, 31),
    builder: (ctx, child) {
      final base = Theme.of(ctx);
      return Theme(
        data: base.copyWith(
          colorScheme: isDark
              ? const ColorScheme.dark(
                  primary: AppColors.primaryLight,
                  onPrimary: Colors.white,
                  surface: AppColors.darkSurface,
                  onSurface: AppColors.darkTextPrimary,
                )
              : const ColorScheme.light(
                  primary: AppColors.primary,
                  onPrimary: Colors.white,
                  surface: AppColors.surface,
                  onSurface: AppColors.textPrimary,
                ),
        ),
        child: child!,
      );
    },
  );

  if (picked != null) {
    controller.text = DateTimePickerHelper.formatDate(picked, format);
  }
}

/// Opens an alarm-style scroll-wheel time picker (with AM/PM selector) and
/// updates [controller] with the formatted `hh:mm AM/PM` string.
Future<TimeOfDay?> pickAlarmTimeIntoController({
  required BuildContext context,
  required TextEditingController controller,
  String title = 'Select Time',
}) async {
  final initial = DateTimePickerHelper.parseTimeOfDay(controller.text);
  final picked = await showModalBottomSheet<TimeOfDay>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AlarmTimePickerSheet(
      title: title,
      initialTime: initial,
    ),
  );

  if (picked != null) {
    controller.text = DateTimePickerHelper.formatTime12Hour(picked);
  }
  return picked;
}

/// Styled read-only picker field matching the app's rounded form inputs.
class PickerFormField extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final VoidCallback onTap;
  final String? hintText;

  const PickerFormField({
    super.key,
    required this.controller,
    required this.icon,
    required this.onTap,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      maxLines: 1,
      style: TextStyle(
        fontSize: 14.5,
        color: context.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: context.textSecondary, fontSize: 14),
        filled: true,
        fillColor: context.surfaceColor,
        contentPadding: const EdgeInsets.fromLTRB(14, 15, 6, 15),
        suffixIconConstraints: const BoxConstraints(
          minWidth: 38,
          minHeight: 38,
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Icon(
            icon,
            size: 18,
            color: context.primaryColor,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: context.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: context.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: context.primaryColor, width: 1.5),
        ),
      ),
    );
  }
}

class _AlarmTimePickerSheet extends StatefulWidget {
  final String title;
  final TimeOfDay initialTime;

  const _AlarmTimePickerSheet({
    required this.title,
    required this.initialTime,
  });

  @override
  State<_AlarmTimePickerSheet> createState() => _AlarmTimePickerSheetState();
}

class _AlarmTimePickerSheetState extends State<_AlarmTimePickerSheet> {
  static const List<({String label, int hour, int minute})> _presets = [
    (label: '08:00 AM', hour: 8, minute: 0),
    (label: '09:00 AM', hour: 9, minute: 0),
    (label: '02:00 PM', hour: 14, minute: 0),
    (label: '04:00 PM', hour: 16, minute: 0),
    (label: '11:59 PM', hour: 23, minute: 59),
  ];

  late int _hour12; // 1..12
  late int _minute; // 0..59
  late bool _isAm;

  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  late FixedExtentScrollController _periodController;

  @override
  void initState() {
    super.initState();
    _isAm = widget.initialTime.period == DayPeriod.am;
    _hour12 = widget.initialTime.hourOfPeriod == 0
        ? 12
        : widget.initialTime.hourOfPeriod;
    _minute = widget.initialTime.minute;

    _hourController = FixedExtentScrollController(initialItem: _hour12 - 1);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
    _periodController = FixedExtentScrollController(initialItem: _isAm ? 0 : 1);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  TimeOfDay get _currentTimeOfDay {
    int hour24;
    if (_isAm) {
      hour24 = _hour12 == 12 ? 0 : _hour12;
    } else {
      hour24 = _hour12 == 12 ? 12 : _hour12 + 12;
    }
    return TimeOfDay(hour: hour24, minute: _minute);
  }

  void _applyTime(TimeOfDay time) {
    final nextAm = time.period == DayPeriod.am;
    final nextHour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final nextMinute = time.minute;

    setState(() {
      _isAm = nextAm;
      _hour12 = nextHour12;
      _minute = nextMinute;
    });

    if (_hourController.hasClients) {
      _hourController.jumpToItem(nextHour12 - 1);
    }
    if (_minuteController.hasClients) {
      _minuteController.jumpToItem(nextMinute);
    }
    if (_periodController.hasClients) {
      _periodController.jumpToItem(nextAm ? 0 : 1);
    }
  }

  void _setAmPm(bool am) {
    if (_isAm == am) return;
    setState(() => _isAm = am);
    if (_periodController.hasClients) {
      _periodController.animateToItem(
        am ? 0 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _openClockDial() async {
    final isDark = context.isDark;
    final current = _currentTimeOfDay;
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      initialEntryMode: TimePickerEntryMode.dial,
      builder: (ctx, child) {
        return MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: false),
          child: Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: isDark
                  ? const ColorScheme.dark(
                      primary: AppColors.primaryLight,
                      onPrimary: Colors.white,
                      surface: AppColors.darkSurface,
                      onSurface: AppColors.darkTextPrimary,
                    )
                  : const ColorScheme.light(
                      primary: AppColors.primary,
                      onPrimary: Colors.white,
                      surface: AppColors.surface,
                      onSurface: AppColors.textPrimary,
                    ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null && mounted) {
      _applyTime(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final hourStr = _hour12.toString().padLeft(2, '0');
    final minStr = _minute.toString().padLeft(2, '0');

    return Container(
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: context.borderColor),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.borderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(
                    Icons.alarm_rounded,
                    size: 20,
                    color: context.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Switch to Clock Dial',
                    onPressed: _openClockDial,
                    icon: Icon(
                      Icons.schedule_outlined,
                      size: 21,
                      color: context.primaryColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 21,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Live alarm-style digital readout + interactive AM / PM toggle
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBackground
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.borderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$hourStr : $minStr',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: context.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Row(
                        children: [
                          _buildMeridiemButton('AM', _isAm, () => _setAmPm(true)),
                          _buildMeridiemButton('PM', !_isAm, () => _setAmPm(false)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Alarm scroll-wheel drum picker
              SizedBox(
                height: 172,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: context.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: context.primaryColor.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        // Hours 01..12
                        Expanded(
                          flex: 2,
                          child: ListWheelScrollView.useDelegate(
                            controller: _hourController,
                            itemExtent: 44,
                            perspective: 0.004,
                            diameterRatio: 1.4,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (idx) {
                              setState(() => _hour12 = (idx % 12) + 1);
                            },
                            childDelegate: ListWheelChildLoopingListDelegate(
                              children: List.generate(12, (idx) {
                                final val = idx + 1;
                                final selected = val == _hour12;
                                return _buildWheelCell(
                                  val.toString().padLeft(2, '0'),
                                  selected,
                                );
                              }),
                            ),
                          ),
                        ),
                        Text(
                          ':',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                        // Minutes 00..59
                        Expanded(
                          flex: 2,
                          child: ListWheelScrollView.useDelegate(
                            controller: _minuteController,
                            itemExtent: 44,
                            perspective: 0.004,
                            diameterRatio: 1.4,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (idx) {
                              setState(() => _minute = idx % 60);
                            },
                            childDelegate: ListWheelChildLoopingListDelegate(
                              children: List.generate(60, (idx) {
                                final selected = idx == _minute;
                                return _buildWheelCell(
                                  idx.toString().padLeft(2, '0'),
                                  selected,
                                );
                              }),
                            ),
                          ),
                        ),
                        // Period AM / PM
                        Expanded(
                          flex: 2,
                          child: ListWheelScrollView(
                            controller: _periodController,
                            itemExtent: 44,
                            perspective: 0.004,
                            diameterRatio: 1.4,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (idx) {
                              setState(() => _isAm = idx == 0);
                            },
                            children: [
                              _buildWheelCell('AM', _isAm),
                              _buildWheelCell('PM', !_isAm),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Quick preset chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _presets.map((preset) {
                    final active = _currentTimeOfDay.hour == preset.hour &&
                        _currentTimeOfDay.minute == preset.minute;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(
                          preset.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? Colors.white
                                : context.textSecondary,
                          ),
                        ),
                        backgroundColor: active
                            ? AppColors.primary
                            : (isDark
                                  ? AppColors.darkBackground
                                  : AppColors.background),
                        side: BorderSide(
                          color: active
                              ? AppColors.primary
                              : context.borderColor,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onPressed: () => _applyTime(
                          TimeOfDay(hour: preset.hour, minute: preset.minute),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, _currentTimeOfDay),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Set Time',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMeridiemButton(
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : context.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildWheelCell(String label, bool selected) {
    return Center(
      child: Text(
        label,
        style: TextStyle(
          fontSize: selected ? 22 : 17,
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          color: selected
              ? context.primaryColor
              : context.textSecondary.withValues(alpha: 0.7),
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
