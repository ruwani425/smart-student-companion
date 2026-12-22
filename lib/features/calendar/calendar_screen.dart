import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../services/local_storage_service.dart';
import '../assignments/assignments_screen.dart';
import '../dashboard/home_screen.dart';
import '../exams/exam_details_screen.dart';
import '../profile/more_screen.dart';
import '../study_planner/study_planner_screen.dart';
import '../timetable/lecture_details_screen.dart';
import '../timetable/timetable_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  String _viewMode = 'Month';
  String _selectedDay = '18';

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

  String get _selectedDayTitle {
    const weekdays = {
      '14': 'Mon, Dec 14',
      '15': 'Tue, Dec 15',
      '16': 'Wed, Dec 16',
      '17': 'Thu, Dec 17',
      '18': 'Fri, Dec 18',
      '19': 'Sat, Dec 19',
      '20': 'Sun, Dec 20',
      '21': 'Mon, Dec 21',
      '22': 'Tue, Dec 22',
      '27': 'Sun, Dec 27',
    };
    return weekdays[_selectedDay] ?? 'Dec $_selectedDay';
  }

  List<Widget> _buildEventsForSelectedDay(
    LocalStorageService storage,
    bool isDark,
  ) {
    final cards = <Widget>[];

    if (_selectedDay == '18') {
      cards.add(
        _buildEventCard(
          title: 'Data Structures Lecture',
          time: '10:00 – 11:30 AM • Eng. Hall 304',
          tag: 'Lecture',
          tagColor: isDark ? AppColors.primaryLight : const Color(0xFF3730A3),
          tagBgColor: isDark
              ? const Color(0xFF232B42)
              : const Color(0xFFE8E7FF),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LectureDetailsScreen()),
          ),
        ),
      );
      cards.add(const SizedBox(height: 12));
      cards.add(
        _buildEventCard(
          title: 'Linear Algebra Review',
          time: '04:00 – 04:45 PM • Focus Session',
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
      );
    } else {
      for (final exam in storage.exams) {
        if (exam.date.contains(' $_selectedDay,')) {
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
        if (a.dueDate.contains(' $_selectedDay,')) {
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
        if (r.date.contains('$_selectedDay,')) {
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'December 2026',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Row(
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
                          Table(
                            children: [
                              TableRow(
                                children: [
                                  _buildDayCell('30', isMuted: true),
                                  _buildDayCell('1'),
                                  _buildDayCell('2'),
                                  _buildDayCell('3'),
                                  _buildDayCell('4'),
                                  _buildDayCell('5'),
                                  _buildDayCell('6'),
                                ],
                              ),
                              TableRow(
                                children: [
                                  _buildDayCell('7'),
                                  _buildDayCell('8'),
                                  _buildDayCell('9'),
                                  _buildDayCell('10'),
                                  _buildDayCell('11'),
                                  _buildDayCell('12'),
                                  _buildDayCell('13'),
                                ],
                              ),
                              TableRow(
                                children: [
                                  _buildDayCell('14'),
                                  _buildDayCell('15'),
                                  _buildDayCell('16'),
                                  _buildDayCell(
                                    '17',
                                    dotColor: const Color(0xFFF59E0B),
                                  ),
                                  _buildDayCell(
                                    '18',
                                    dotColor: context.primaryColor,
                                  ),
                                  _buildDayCell(
                                    '19',
                                    dotColor: const Color(0xFFF59E0B),
                                  ),
                                  _buildDayCell('20'),
                                ],
                              ),
                              TableRow(
                                children: [
                                  _buildDayCell(
                                    '21',
                                    dotColor: AppColors.accentTeal,
                                  ),
                                  _buildDayCell(
                                    '22',
                                    dotColor: const Color(0xFFEF4444),
                                  ),
                                  _buildDayCell('23'),
                                  _buildDayCell('24'),
                                  _buildDayCell('25'),
                                  _buildDayCell('26'),
                                  _buildDayCell(
                                    '27',
                                    dotColor: const Color(0xFFEF4444),
                                  ),
                                ],
                              ),
                            ],
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildDayCell('14'),
                              _buildDayCell('15'),
                              _buildDayCell('16'),
                              _buildDayCell(
                                '17',
                                dotColor: const Color(0xFFF59E0B),
                              ),
                              _buildDayCell(
                                '18',
                                dotColor: context.primaryColor,
                              ),
                              _buildDayCell(
                                '19',
                                dotColor: const Color(0xFFF59E0B),
                              ),
                              _buildDayCell('20'),
                            ],
                          ),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildDayCell(
    String day, {
    bool isMuted = false,
    Color? dotColor,
  }) {
    final isSelected = !isMuted && _selectedDay == day;
    return GestureDetector(
      onTap: isMuted ? null : () => setState(() => _selectedDay = day),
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
                  day,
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
