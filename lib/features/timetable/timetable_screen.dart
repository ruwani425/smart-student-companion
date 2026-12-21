import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../assignments/assignments_screen.dart';
import '../calendar/calendar_screen.dart';
import '../dashboard/home_screen.dart';
import '../profile/more_screen.dart';
import 'add_lecture_screen.dart';
import 'lecture_details_screen.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  int _selectedDayIndex = 4;

  static const _days = [
    (day: 'Mon', date: '14'),
    (day: 'Tue', date: '15'),
    (day: 'Wed', date: '16'),
    (day: 'Thu', date: '17'),
    (day: 'Fri', date: '18'),
    (day: 'Sat', date: '19'),
    (day: 'Sun', date: '20'),
  ];

  void _onNavTap(int index) {
    if (index == 1) return;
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
      case 2:
        target = const AssignmentsScreen();
        break;
      case 3:
        target = const CalendarScreen();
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

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Week 12 • Dec 14 – Dec 20',
                          style: TextStyle(
                            fontSize: 13,
                            color: context.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Weekly Timetable',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddLectureScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 17, color: Colors.white),
                    label: const Text(
                      'Add Lecture',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 8,
                ),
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
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(_days.length, (i) {
                    return _buildDayItem(
                      _days[i].day,
                      _days[i].date,
                      _selectedDayIndex == i,
                      () => setState(() => _selectedDayIndex = i),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 26),
              _buildTimeSlotRow('10:00', [
                _buildClassCard(
                  code: 'CS 202',
                  time: '10:00 – 11:30',
                  title: 'Data Structures',
                  location: 'Eng. Hall 304 • Prof. Sarah Jenkins',
                  bgColor: isDark
                      ? const Color(0xFF232B42)
                      : const Color(0xFFECEBFF),
                  codeColor: isDark
                      ? AppColors.primaryLight
                      : const Color(0xFF4338CA),
                  titleColor: isDark ? Colors.white : const Color(0xFF1E1B4B),
                  subtitleColor: isDark
                      ? const Color(0xFFCBD5E1)
                      : const Color(0xFF312E81),
                ),
              ]),
              const SizedBox(height: 18),
              _buildTimeSlotRow('12:00', [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    'Lunch & Free Period',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 18),
              _buildTimeSlotRow('13:30', [
                _buildClassCard(
                  code: 'MATH 204',
                  time: '13:30 – 15:00',
                  title: 'Linear Algebra',
                  location: 'Science 112 • Dr. Marcus Vance',
                  bgColor: isDark
                      ? const Color(0xFF2B2342)
                      : const Color(0xFFF6ECFF),
                  codeColor: isDark
                      ? const Color(0xFFD8B4FE)
                      : const Color(0xFF6D28D9),
                  titleColor: isDark ? Colors.white : const Color(0xFF3B0764),
                  subtitleColor: isDark
                      ? const Color(0xFFE9D5FF)
                      : const Color(0xFF581C87),
                ),
              ]),
              const SizedBox(height: 18),
              _buildTimeSlotRow('15:30', [
                _buildClassCard(
                  code: 'CS 301',
                  time: '15:30 – 17:00',
                  title: 'Operating Systems Lab',
                  location: 'Computing Lab 2 • TA Elena Rostova',
                  bgColor: isDark
                      ? const Color(0xFF15383A)
                      : AppColors.accentTealSoft,
                  codeColor: isDark
                      ? AppColors.accentTealLight
                      : const Color(0xFF0F766E),
                  titleColor: isDark ? Colors.white : const Color(0xFF042F2E),
                  subtitleColor: isDark
                      ? const Color(0xFF99F6E4)
                      : const Color(0xFF115E59),
                ),
              ]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 1,
        onTap: _onNavTap,
      ),
    );
  }

  Widget _buildDayItem(
    String day,
    String date,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              day,
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.85)
                    : context.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              date,
              style: TextStyle(
                fontSize: 15,
                color: isSelected ? Colors.white : context.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlotRow(String time, List<Widget> children) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 48,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              time,
              style: TextStyle(
                fontSize: 13,
                color: context.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildClassCard({
    required String code,
    required String time,
    required String title,
    required String location,
    required Color bgColor,
    required Color codeColor,
    required Color titleColor,
    required Color subtitleColor,
  }) {
    final isDark = context.isDark;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LectureDetailsScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.12)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    code,
                    style: TextStyle(
                      color: codeColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              location,
              style: TextStyle(
                fontSize: 12.5,
                color: subtitleColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
