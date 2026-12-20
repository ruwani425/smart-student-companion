import 'package:material_ui/material_ui.dart';

import '../../screens/home_screen.dart';
import '../assignments/assignments_screen.dart';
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
  static const Color _bgLight = Color(0xFFF8FAFC);
  static const Color _borderLight = Color(0xFFE2E8F0);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _primaryIndigo = Color(0xFF4F46E5);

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'December 2026',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _borderLight),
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _borderLight),
                  boxShadow: [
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
                              _buildDayCell('18', dotColor: _primaryIndigo),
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
                                dotColor: const Color(0xFF0D9488),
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
                          _buildDayCell('18', dotColor: _primaryIndigo),
                          _buildDayCell(
                            '19',
                            dotColor: const Color(0xFFF59E0B),
                          ),
                          _buildDayCell('20'),
                        ],
                      ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildLegendItem(_primaryIndigo, 'Lectures'),
                        _buildLegendItem(const Color(0xFFF59E0B), 'Assignments'),
                        _buildLegendItem(const Color(0xFFEF4444), 'Exams'),
                        _buildLegendItem(const Color(0xFF0D9488), 'Study'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Events on $_selectedDayTitle',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              _buildEventCard(
                title: 'Data Structures Lecture',
                time: '10:00 – 11:30 AM • Eng. Hall 304',
                tag: 'Lecture',
                tagColor: const Color(0xFF3730A3),
                tagBgColor: const Color(0xFFE8E7FF),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LectureDetailsScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildEventCard(
                title: 'Linear Algebra Review',
                time: '04:00 – 04:45 PM • Focus Session',
                tag: 'Study',
                tagColor: const Color(0xFF065F46),
                tagBgColor: const Color(0xFFB9F3EA),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const StudyPlannerScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildModeTab(String label) {
    final active = _viewMode == label;
    return GestureDetector(
      onTap: () => setState(() => _viewMode = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE0DCFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF3730A3) : _textSecondary,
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
                color: isSelected ? _primaryIndigo : Colors.transparent,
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
                        : (isMuted ? const Color(0xFF94A3B8) : _textPrimary),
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

  static Widget _buildLegendItem(Color color, String label) {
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
          style: const TextStyle(
            fontSize: 11.5,
            color: _textSecondary,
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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _borderLight),
          boxShadow: [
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
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: _textSecondary,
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

  Widget _buildBottomNavBar() {
    const items = [
      (icon: Icons.home_outlined, label: 'Home'),
      (icon: Icons.view_week_outlined, label: 'Timetable'),
      (icon: Icons.check_circle_outline_rounded, label: 'Tasks'),
      (icon: Icons.calendar_month_rounded, label: 'Calendar'),
      (icon: Icons.menu_rounded, label: 'More'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _borderLight)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final selected = i == 3;
            final item = items[i];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _onNavTap(i),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFE0DCFF)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      item.icon,
                      size: 20,
                      color: selected
                          ? const Color(0xFF1E1B4B)
                          : _textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.w500,
                      color: selected ? _primaryIndigo : _textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }),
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
      style: const TextStyle(
        color: Color(0xFF64748B),
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
