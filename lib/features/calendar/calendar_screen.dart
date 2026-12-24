import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/date_time_picker_field.dart';
import '../../services/local_storage_service.dart';
import '../assignments/assignments_screen.dart';
import '../dashboard/home_screen.dart';
import '../exams/exam_details_screen.dart';
import '../profile/more_screen.dart';
import '../study_planner/study_planner_screen.dart';
import '../timetable/timetable_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const List<String> _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const List<String> _shortMonths = [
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
  static const List<String> _shortWeekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  String _viewMode = 'Month';
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _onNavTap(int index) {
    if (index == 3) return;
    if (index == 0) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
      return;
    }

    Widget? target;
    switch (index) {
      case 1:
        target = const TimetableScreen();
        break;
      case 2:
        target = const AssignmentsScreen();
        break;
      case 4:
        target = const MoreScreen();
        break;
    }
    if (target != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => target!),
      );
    }
  }

  String get _monthTitle =>
      '${_fullMonths[_focusedMonth.month - 1]} ${_focusedMonth.year}';

  String get _selectedDayTitle {
    final wd = _shortWeekdays[_selectedDate.weekday - 1];
    final mon = _shortMonths[_selectedDate.month - 1];
    return '$wd, $mon ${_selectedDate.day}';
  }

  bool _sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _matchesDateString(String raw, DateTime target) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    final datePart = trimmed.contains(',') && trimmed.contains('/')
        ? trimmed.split(',').first.trim()
        : trimmed.replaceAll(RegExp(r',\s*\d{1,2}:\d{2}\s*(AM|PM)?$'), '').trim();
    final parsed = DateTimePickerHelper.parseDate(
      datePart,
      fallback: DateTime(1900),
    );
    if (parsed.year != 1900) {
      return _sameDate(parsed, target);
    }
    final shortMon = _shortMonths[target.month - 1];
    return trimmed.contains('$shortMon ${target.day}') ||
        trimmed.contains('${target.month.toString().padLeft(2, '0')}/${target.day.toString().padLeft(2, '0')}/${target.year}');
  }

  Color? _dotColorForDate(LocalStorageService storage, DateTime date) {
    if (storage.exams.any((e) => _matchesDateString(e.date, date))) {
      return const Color(0xFFEF4444);
    }
    if (storage.assignments.any((a) => _matchesDateString(a.dueDate, date))) {
      return const Color(0xFFF59E0B);
    }
    if (storage.studySessions.any((s) => _matchesDateString(s.date, date))) {
      return AppColors.accentTeal;
    }
    if (storage.reminders.any((r) => _matchesDateString(r.date, date))) {
      return context.primaryColor;
    }
    return null;
  }

  List<Widget> _buildEventsForSelectedDay(
    LocalStorageService storage,
    bool isDark,
  ) {
    final cards = <Widget>[];

    for (final session in storage.studySessions) {
      if (_matchesDateString(session.date, _selectedDate)) {
        cards.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildEventCard(
              title: session.topic,
              time:
                  '${session.startTime} • ${session.targetMinutes} min • ${session.courseCode}',
              tag: 'Study',
              tagColor: isDark
                  ? AppColors.accentTealLight
                  : AppColors.accentTealDark,
              tagBgColor: isDark
                  ? const Color(0xFF15383A)
                  : const Color(0xFFB9F3EA),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StudyPlannerScreen()),
              ),
            ),
          ),
        );
      }
    }

    for (final exam in storage.exams) {
      if (_matchesDateString(exam.date, _selectedDate)) {
        cards.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildEventCard(
              title: '${exam.title} (${exam.examType})',
              time: '${exam.startTime} • ${exam.location}',
              tag: 'Exam',
              tagColor: isDark
                  ? const Color(0xFFFCA5A5)
                  : AppColors.dangerDark,
              tagBgColor: isDark
                  ? AppColors.danger.withValues(alpha: 0.22)
                  : AppColors.dangerSoft,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ExamDetailsScreen(examId: exam.id),
                ),
              ),
            ),
          ),
        );
      }
    }

    for (final a in storage.assignments) {
      if (_matchesDateString(a.dueDate, _selectedDate)) {
        cards.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildEventCard(
              title: a.title,
              time: '${a.courseCode} • ${a.dueDate}',
              tag: 'Assignment',
              tagColor: isDark
                  ? const Color(0xFFFCD34D)
                  : AppColors.warningDark,
              tagBgColor: isDark
                  ? AppColors.warning.withValues(alpha: 0.22)
                  : AppColors.warningSoft,
              onTap: () => _onNavTap(2),
            ),
          ),
        );
      }
    }

    for (final r in storage.reminders) {
      if (_matchesDateString(r.date, _selectedDate)) {
        cards.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildEventCard(
              title: r.title,
              time: '${r.time} • ${r.courseCode}',
              tag: 'Reminder',
              tagColor: isDark
                  ? AppColors.primaryLight
                  : const Color(0xFF3730A3),
              tagBgColor: isDark
                  ? const Color(0xFF232B42)
                  : const Color(0xFFE8E7FF),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StudyPlannerScreen()),
              ),
            ),
          ),
        );
      }
    }

    if (cards.isEmpty) {
      cards.add(
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.borderColor),
          ),
          child: Text(
            'No scheduled events on $_selectedDayTitle.',
            style: TextStyle(fontSize: 13.5, color: context.textSecondary),
          ),
        ),
      );
    }

    return cards;
  }

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: context.bgColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 32,
                              ),
                              onPressed: () => setState(() {
                                _focusedMonth = DateTime(
                                  _focusedMonth.year,
                                  _focusedMonth.month - 1,
                                  1,
                                );
                              }),
                              icon: Icon(
                                Icons.chevron_left_rounded,
                                color: context.textPrimary,
                              ),
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _monthTitle,
                                  style: TextStyle(
                                    fontSize: 18.5,
                                    fontWeight: FontWeight.bold,
                                    color: context.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 32,
                              ),
                              onPressed: () => setState(() {
                                _focusedMonth = DateTime(
                                  _focusedMonth.year,
                                  _focusedMonth.month + 1,
                                  1,
                                );
                              }),
                              icon: Icon(
                                Icons.chevron_right_rounded,
                                color: context.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildModeTab('Month'),
                            _buildModeTab('Week'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: context.borderColor),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                    ),
                    child: Column(
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _WeekdayLabel('M'),
                            _WeekdayLabel('T'),
                            _WeekdayLabel('W'),
                            _WeekdayLabel('T'),
                            _WeekdayLabel('F'),
                            _WeekdayLabel('S'),
                            _WeekdayLabel('S'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_viewMode == 'Month')
                          _buildMonthTable(storage)
                        else
                          _buildWeekRow(storage),
                        const SizedBox(height: 12),
                        Divider(height: 1, color: context.dividerColor),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildLegendItem(context.primaryColor, 'Lectures'),
                            _buildLegendItem(
                              const Color(0xFFF59E0B),
                              'Assignments',
                            ),
                            _buildLegendItem(const Color(0xFFEF4444), 'Exams'),
                            _buildLegendItem(AppColors.accentTeal, 'Study'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Events on $_selectedDayTitle',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._buildEventsForSelectedDay(storage, isDark),
                ],
              ),
            ),
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: 3,
            onTap: _onNavTap,
          ),
        );
      },
    );
  }

  Widget _buildModeTab(String label) {
    final isDark = context.isDark;
    final active = _viewMode == label;
    return GestureDetector(
      onTap: () => setState(() => _viewMode = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? (isDark ? AppColors.primaryLight : AppColors.primarySoft)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active
                ? (isDark ? AppColors.darkBackground : const Color(0xFF3730A3))
                : context.textSecondary,
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }

  Widget _buildMonthTable(LocalStorageService storage) {
    final firstWeekdayOffset = _focusedMonth.weekday - 1;
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final totalCells = ((firstWeekdayOffset + daysInMonth + 6) ~/ 7) * 7;
    final startDate = _focusedMonth.subtract(Duration(days: firstWeekdayOffset));

    final rows = <TableRow>[];
    for (var rowStart = 0; rowStart < totalCells; rowStart += 7) {
      rows.add(
        TableRow(
          children: List.generate(7, (col) {
            final cellDate = startDate.add(Duration(days: rowStart + col));
            final isCurrentMonth = cellDate.month == _focusedMonth.month;
            return _buildDayCell(
              cellDate,
              isMuted: !isCurrentMonth,
              dotColor: isCurrentMonth
                  ? _dotColorForDate(storage, cellDate)
                  : null,
            );
          }),
        ),
      );
    }
    return Table(children: rows);
  }

  Widget _buildWeekRow(LocalStorageService storage) {
    final monday = _selectedDate.subtract(
      Duration(days: _selectedDate.weekday - 1),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (i) {
        final cellDate = monday.add(Duration(days: i));
        return _buildDayCell(
          cellDate,
          dotColor: _dotColorForDate(storage, cellDate),
        );
      }),
    );
  }

  Widget _buildDayCell(
    DateTime date, {
    bool isMuted = false,
    Color? dotColor,
  }) {
    final isSelected = !isMuted && _sameDate(_selectedDate, date);
    return GestureDetector(
      onTap: isMuted ? null : () => setState(() => _selectedDate = date),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  date.day.toString(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : (isMuted ? AppColors.textMuted : context.textPrimary),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: dotColor ?? Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: context.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEventCard({
    required String title,
    required String time,
    required String tag,
    required Color tagColor,
    required Color tagBgColor,
    required VoidCallback onTap,
  }) {
    final isDark = context.isDark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: tagBgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tag,
                style: TextStyle(
                  color: tagColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String text;

  const _WeekdayLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: context.textSecondary,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
