import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../assignments/add_assignment_screen.dart';
import '../assignments/assignment_details_screen.dart';
import '../assignments/assignments_screen.dart';
import '../calendar/calendar_screen.dart';
import '../exams/exams_screen.dart';
import '../notes/create_note_screen.dart';
import '../profile/more_screen.dart';
import '../profile/notifications_screen.dart';
import '../profile/student_profile_screen.dart';
import '../study_planner/study_planner_screen.dart';
import '../timetable/add_lecture_screen.dart';
import '../timetable/lecture_details_screen.dart';
import '../timetable/timetable_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    final isDark = context.isDark;
    return Scaffold(
      backgroundColor: context.bgColor,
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
                trailingColor: context.textSecondary,
              ),
              const SizedBox(height: 12),
              _buildOverviewGrid(),
              const SizedBox(height: 24),
              _buildSectionHeader(
                title: "Today's Lectures",
                trailingText: 'View All',
                trailingColor: context.primaryColor,
                onTrailingTap: () => _onNavTap(1),
              ),
              const SizedBox(height: 12),
              _buildLectureTile(
                iconBg: isDark
                    ? const Color(0xFF232B42)
                    : AppColors.primarySurface,
                leading: Icon(
                  Icons.code_rounded,
                  color: context.primaryColor,
                  size: 20,
                ),
                title: 'Data Structures',
                subtitle: '10:00 – 11:30 AM • Eng. Hall 304',
                badgeText: 'In 15m',
              ),
              const SizedBox(height: 10),
              _buildLectureTile(
                iconBg: isDark
                    ? const Color(0xFF2B2342)
                    : const Color(0xFFF5E8FF),
                leading: Text(
                  'Σ',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? const Color(0xFFC084FC)
                        : const Color(0xFF7E22CE),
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
                trailingColor: context.primaryColor,
                onTrailingTap: () => _onNavTap(2),
              ),
              const SizedBox(height: 12),
              _buildUpcomingAssignmentCard(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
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
              color: context.surfaceColor,
              border: Border.all(color: context.borderColor, width: 1.5),
            ),
            child: ClipOval(
              child: Image.network(
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=256&auto=format&fit=crop',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(
                  Icons.person_rounded,
                  color: context.primaryColor,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fri, Dec 18, 2026',
                style: TextStyle(
                  fontSize: 12.5,
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Good Morning, Alex!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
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
              color: context.surfaceColor,
              shape: BoxShape.circle,
              border: Border.all(color: context.borderColor),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  color: context.textPrimary,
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
    final isDark = context.isDark;
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionTile(
            icon: Icons.add_task_rounded,
            label: 'Add Task',
            circleColor: isDark
                ? AppColors.primaryLight
                : const Color(0xFFE8E7FF),
            iconColor: isDark
                ? AppColors.darkBackground
                : AppColors.primaryDark,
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
            circleColor: isDark
                ? const Color(0xFFE0B3FA)
                : AppColors.accentPurpleSoft,
            iconColor: isDark
                ? AppColors.darkBackground
                : AppColors.primaryDark,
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
            circleColor: isDark
                ? AppColors.accentTealLight
                : const Color(0xFFB9F3EA),
            iconColor: isDark
                ? AppColors.darkBackground
                : AppColors.textPrimary,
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
            circleColor: isDark ? const Color(0xFF283246) : AppColors.divider,
            iconColor: isDark ? Colors.white : AppColors.textPrimary,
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
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor),
          boxShadow: context.isDark
              ? null
              : [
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
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: context.textPrimary,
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
          style: TextStyle(
            fontSize: 17.5,
            fontWeight: FontWeight.bold,
            color: context.textPrimary,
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
    final isDark = context.isDark;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildOverviewTile(
                title: 'Subjects',
                icon: Icons.menu_book_outlined,
                iconColor: context.primaryColor,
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
                iconColor: isDark ? const Color(0xFFFBBF24) : AppColors.warning,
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
                iconColor: isDark
                    ? const Color(0xFFA78BFA)
                    : AppColors.accentPurple,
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
                iconColor: isDark
                    ? AppColors.accentTealLight
                    : AppColors.accentTeal,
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
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.borderColor),
          boxShadow: context.isDark
              ? null
              : [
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
                  style: TextStyle(
                    fontSize: 13.5,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(icon, color: iconColor, size: 19),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12.5,
                color: context.textSecondary,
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
    final isDark = context.isDark;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LectureDetailsScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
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
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.textSecondary,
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
                  color: isDark
                      ? AppColors.primaryLight.withValues(alpha: 0.2)
                      : AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: context.primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                color: context.textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingAssignmentCard() {
    final isDark = context.isDark;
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
                  color: _assignmentDone
                      ? context.primaryColor
                      : Colors.transparent,
                  border: Border.all(
                    color: _assignmentDone
                        ? context.primaryColor
                        : (isDark
                            ? const Color(0xFF475569)
                            : AppColors.textMuted),
                    width: 1.8,
                  ),
                ),
                child: _assignmentDone
                    ? Icon(
                        Icons.check,
                        size: 14,
                        color: isDark
                            ? AppColors.darkBackground
                            : Colors.white,
                      )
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
                      color: _assignmentDone
                          ? context.textSecondary
                          : context.textPrimary,
                      decoration: _assignmentDone
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'CS 301 • Due Tomorrow, 11:59 PM',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFFFDF0D5)
                    : AppColors.warningSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'High',
                style: TextStyle(
                  color: Color(0xFF6B4412),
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
