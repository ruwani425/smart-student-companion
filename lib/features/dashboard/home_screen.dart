import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/profile_avatar.dart';
import '../../models/assignment.dart';
import '../../models/lecture.dart';
import '../../services/local_storage_service.dart';
import '../assignments/add_assignment_screen.dart';
import '../assignments/assignment_details_screen.dart';
import '../assignments/assignments_screen.dart';
import '../assistant/study_assistant_screen.dart';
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
    final storage = LocalStorageService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        const weekdays = [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ];
        final todayName = weekdays[DateTime.now().weekday - 1];
        final lecturesForToday = storage.lectures
            .where((l) => l.dayOfWeek == todayName)
            .toList();
        final showingToday = lecturesForToday.isNotEmpty;
        final todayLectures = (showingToday
                ? lecturesForToday
                : storage.lectures)
            .take(2)
            .toList();
        final Assignment? featuredAssignment = storage.assignments.isEmpty
            ? null
            : storage.assignments.firstWhere(
                (a) => !a.isCompleted && a.status != 'Overdue',
                orElse: () => storage.assignments.firstWhere(
                  (a) => !a.isCompleted,
                  orElse: () => storage.assignments.first,
                ),
              );

        return Scaffold(
          backgroundColor: context.bgColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(storage),
                  const SizedBox(height: 20),
                  _buildQuickActions(),
                  const SizedBox(height: 14),
                  _buildAssistantBanner(),
                  const SizedBox(height: 22),
                  _buildSectionHeader(
                    title: 'Academic Overview',
                    trailingText: 'Current Semester',
                    trailingColor: context.textSecondary,
                  ),
                  const SizedBox(height: 12),
                  _buildOverviewGrid(storage),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    title: showingToday ? "Today's Lectures" : 'Upcoming Lectures',
                    trailingText: 'View All',
                    trailingColor: context.primaryColor,
                    onTrailingTap: () => _onNavTap(1),
                  ),
                  const SizedBox(height: 12),
                  if (todayLectures.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Text(
                        'No lectures scheduled today.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: context.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...List.generate(todayLectures.length, (i) {
                      final lecture = todayLectures[i];
                      final isFirst = i == 0;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i < todayLectures.length - 1 ? 10 : 0,
                        ),
                        child: _buildLectureTile(
                          lecture: lecture,
                          iconBg: isFirst
                              ? (isDark
                                    ? const Color(0xFF232B42)
                                    : AppColors.primarySurface)
                              : (isDark
                                    ? const Color(0xFF2B2342)
                                    : const Color(0xFFF5E8FF)),
                          leading: isFirst
                              ? Icon(
                                  Icons.code_rounded,
                                  color: context.primaryColor,
                                  size: 20,
                                )
                              : Text(
                                  'Σ',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? const Color(0xFFC084FC)
                                        : const Color(0xFF7E22CE),
                                  ),
                                ),
                          badgeText: isFirst ? 'In 15m' : null,
                          showChevron: !isFirst,
                        ),
                      );
                    }),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    title: 'Upcoming Assignments',
                    trailingText: 'View All',
                    trailingColor: context.primaryColor,
                    onTrailingTap: () => _onNavTap(2),
                  ),
                  const SizedBox(height: 12),
                  if (featuredAssignment == null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Text(
                        'All caught up! No upcoming assignments.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: context.textSecondary,
                        ),
                      ),
                    )
                  else
                    _buildUpcomingAssignmentCard(storage, featuredAssignment),
                ],
              ),
            ),
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: _currentIndex,
            onTap: _onNavTap,
          ),
        );
      },
    );
  }

  Widget _buildHeader(LocalStorageService storage) {
    final trimmedName = storage.profile.name.trim();
    final firstName = trimmedName.isEmpty ? 'Student' : trimmedName.split(' ').first;
    final hasUnread = storage.unreadRemindersCount > 0;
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
            child: ProfileAvatar(
              profile: storage.profile,
              size: 46,
              fallbackBgColor: context.surfaceColor,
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
                'Good Morning, $firstName!',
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
                if (hasUnread)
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

  Widget _buildAssistantBanner() {
    final isDark = context.isDark;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const StudyAssistantScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF232B45) : const Color(0xFFECEBFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? AppColors.primaryLight.withValues(alpha: 0.35)
                : const Color(0xFFDAD7FF),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ask AI Study Assistant',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ask about subjects, deadlines, or study plans',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.primaryColor,
              size: 22,
            ),
          ],
        ),
      ),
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

  Widget _buildOverviewGrid(LocalStorageService storage) {
    final isDark = context.isDark;
    final studiedHours = storage.totalStudiedHoursThisWeek.round();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildOverviewTile(
                title: 'Subjects',
                icon: Icons.menu_book_outlined,
                iconColor: context.primaryColor,
                value: '${storage.subjectCount}',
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
                value: '${storage.pendingAssignmentsCount}',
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
                value: '${storage.exams.length}',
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
                value: '$studiedHours hrs',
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
    required Lecture lecture,
    required Color iconBg,
    required Widget leading,
    String? badgeText,
    bool showChevron = false,
  }) {
    final isDark = context.isDark;
    final formattedTime = lecture.id == 'l1'
        ? '10:00 – 11:30 AM'
        : (lecture.id == 'l2' ? '01:30 – 03:00 PM' : lecture.timeRange);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LectureDetailsScreen(lectureId: lecture.id),
        ),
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
                    lecture.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$formattedTime • ${lecture.location}',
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

  Widget _buildUpcomingAssignmentCard(
    LocalStorageService storage,
    Assignment assignment,
  ) {
    final isDark = context.isDark;
    final done = assignment.isCompleted;
    final dueLabel = assignment.id == 'a2'
        ? 'Due Tomorrow, 11:59 PM'
        : 'Due ${assignment.dueDate}';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AssignmentDetailsScreen(
            assignmentId: assignment.id,
            courseCode: assignment.courseCode,
            title: assignment.title,
            dueDateText: dueLabel,
            priority: '${assignment.priority} Priority',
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
                HapticFeedback.lightImpact();
                storage.toggleAssignmentCompletion(assignment.id);
              },
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? context.primaryColor : Colors.transparent,
                  border: Border.all(
                    color: done
                        ? context.primaryColor
                        : (isDark
                              ? const Color(0xFF475569)
                              : AppColors.textMuted),
                    width: 1.8,
                  ),
                ),
                child: done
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
                    assignment.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: done ? context.textSecondary : context.textPrimary,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${assignment.courseCode} • $dueLabel',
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
              child: Text(
                assignment.priority,
                style: const TextStyle(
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
