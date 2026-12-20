import 'package:material_ui/material_ui.dart';

import '../features/assignments/add_assignment_screen.dart';
import '../features/assignments/assignment_details_screen.dart';
import '../features/assignments/assignments_screen.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/exams/exams_screen.dart';
import '../features/notes/create_note_screen.dart';
import '../features/profile/more_screen.dart';
import '../features/profile/notifications_screen.dart';
import '../features/profile/student_profile_screen.dart';
import '../features/study_planner/study_planner_screen.dart';
import '../features/timetable/add_lecture_screen.dart';
import '../features/timetable/lecture_details_screen.dart';
import '../features/timetable/timetable_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _bgLight = Color(0xFFF8FAFC);
  static const Color _borderLight = Color(0xFFE2E8F0);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _primaryIndigo = Color(0xFF4F46E5);

  int _currentIndex = 0;
  bool _assignmentDone = false;

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    setState(() {
      _currentIndex = index;
    });

    Widget? target;
    switch (index) {
      case 1:
        target = const TimetableScreen();
        break;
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
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => target!),
      ).then((_) {
        if (mounted) {
          setState(() {
            _currentIndex = 0;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildQuickActions(),
              const SizedBox(height: 24),
              _buildSectionHeader(
                title: 'Academic Overview',
                trailingText: 'Fall Semester',
                trailingColor: _textSecondary,
              ),
              const SizedBox(height: 12),
              _buildOverviewGrid(),
              const SizedBox(height: 24),
              _buildSectionHeader(
                title: "Today's Lectures",
                trailingText: 'View All',
                trailingColor: _primaryIndigo,
                onTrailingTap: () => _onNavTap(1),
              ),
              const SizedBox(height: 12),
              _buildLectureTile(
                iconBg: const Color(0xFFEEF2FF),
                leading: const Icon(
                  Icons.code_rounded,
                  color: _primaryIndigo,
                  size: 20,
                ),
                title: 'Data Structures',
                subtitle: '10:00 – 11:30 AM • Eng. Hall 304',
                badgeText: 'In 15m',
              ),
              const SizedBox(height: 10),
              _buildLectureTile(
                iconBg: const Color(0xFFF5E8FF),
                leading: const Text(
                  'Σ',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7E22CE),
                  ),
                ),
                title: 'Linear Algebra',
                subtitle: '01:30 – 03:00 PM • Science 112',
                showChevron: true,
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(
                title: 'Upcoming Assignments',
                trailingText: 'View All',
                trailingColor: _primaryIndigo,
                onTrailingTap: () => _onNavTap(2),
              ),
              const SizedBox(height: 12),
              _buildUpcomingAssignmentCard(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StudentProfileScreen()),
          ),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: _borderLight, width: 1.5),
            ),
            child: ClipOval(
              child: Image.network(
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=256&auto=format&fit=crop',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.person_rounded,
                  color: _primaryIndigo,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fri, Dec 18, 2026',
                style: TextStyle(
                  fontSize: 12.5,
                  color: _textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Good Morning, Alex!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          ),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: _borderLight),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: _textPrimary,
                  size: 22,
                ),
                Positioned(
                  top: 10,
                  right: 11,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionTile(
            icon: Icons.add_task_rounded,
            label: 'Add Task',
            circleColor: const Color(0xFFE8E7FF),
            iconColor: const Color(0xFF1E1B4B),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddAssignmentScreen()),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickActionTile(
            icon: Icons.edit_calendar_rounded,
            label: 'Lecture',
            circleColor: const Color(0xFFF3E8FF),
            iconColor: const Color(0xFF1E1B4B),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddLectureScreen()),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickActionTile(
            icon: Icons.timer_outlined,
            label: 'Focus',
            circleColor: const Color(0xFFB9F3EA),
            iconColor: const Color(0xFF0F172A),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudyPlannerScreen()),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickActionTile(
            icon: Icons.note_add_outlined,
            label: 'Note',
            circleColor: const Color(0xFFF1F5F9),
            iconColor: const Color(0xFF0F172A),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateNoteScreen()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required String label,
    required Color circleColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String trailingText,
    required Color trailingColor,
    VoidCallback? onTrailingTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17.5,
            fontWeight: FontWeight.bold,
            color: _textPrimary,
          ),
        ),
        GestureDetector(
          onTap: onTrailingTap,
          child: Text(
            trailingText,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: trailingColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildOverviewTile(
                title: 'Subjects',
                icon: Icons.menu_book_outlined,
                iconColor: _primaryIndigo,
                value: '4',
                subtitle: 'Enrolled courses',
                onTap: () => _onNavTap(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOverviewTile(
                title: 'Assignments',
                icon: Icons.assignment_late_outlined,
                iconColor: const Color(0xFFD97706),
                value: '3',
                subtitle: 'Pending tasks',
                onTap: () => _onNavTap(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildOverviewTile(
                title: 'Exams',
                icon: Icons.school_outlined,
                iconColor: const Color(0xFF7C3AED),
                value: '2',
                subtitle: 'Upcoming',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ExamsScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOverviewTile(
                title: 'Study Time',
                icon: Icons.schedule_rounded,
                iconColor: const Color(0xFF0D9488),
                value: '5 hrs',
                subtitle: 'Studied this week',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StudyPlannerScreen()),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewTile({
    required String title,
    required IconData icon,
    required Color iconColor,
    required String value,
    required String subtitle,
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: _textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(icon, color: iconColor, size: 19),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12.5,
                color: _textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLectureTile({
    required Color iconBg,
    required Widget leading,
    required String title,
    required String subtitle,
    String? badgeText,
    bool showChevron = false,
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LectureDetailsScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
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
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: leading),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (badgeText != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    color: _primaryIndigo,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (showChevron)
              const Icon(
                Icons.chevron_right_rounded,
                color: _textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingAssignmentCard() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const AssignmentDetailsScreen(
            courseCode: 'CS 301',
            title: 'Operating Systems Lab 3',
            dueDateText: 'Due Tomorrow, 11:59 PM',
            priority: 'High Priority',
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _assignmentDone = !_assignmentDone;
                });
              },
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _assignmentDone ? _primaryIndigo : Colors.transparent,
                  border: Border.all(
                    color: _assignmentDone
                        ? _primaryIndigo
                        : const Color(0xFF94A3B8),
                    width: 1.8,
                  ),
                ),
                child: _assignmentDone
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Operating Systems Lab 3',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _assignmentDone ? _textSecondary : _textPrimary,
                      decoration:
                          _assignmentDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'CS 301 • Due Tomorrow, 11:59 PM',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'High',
                style: TextStyle(
                  color: Color(0xFF92400E),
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
      (icon: Icons.home_rounded, label: 'Home'),
      (icon: Icons.view_week_outlined, label: 'Timetable'),
      (icon: Icons.check_circle_outline_rounded, label: 'Tasks'),
      (icon: Icons.calendar_today_outlined, label: 'Calendar'),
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
            final selected = _currentIndex == i;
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
