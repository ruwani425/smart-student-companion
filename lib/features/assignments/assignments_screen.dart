import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../models/assignment.dart';
import '../../services/local_storage_service.dart';
import '../calendar/calendar_screen.dart';
import '../dashboard/home_screen.dart';
import '../profile/more_screen.dart';
import '../timetable/timetable_screen.dart';
import 'add_assignment_screen.dart';
import 'assignment_details_screen.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  String _selectedFilter = 'All';

  List<Assignment> _filteredAssignments(List<Assignment> all) {
    if (_selectedFilter == 'All') return all;
    if (_selectedFilter == 'Low Priority') {
      return all.where((a) => a.priority == 'Low').toList();
    }
    return all.where((a) => a.status == _selectedFilter).toList();
  }

  void _onNavTap(int index) {
    if (index == 2) return;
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
    final storage = LocalStorageService.instance;
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final visible = _filteredAssignments(storage.assignments);
        final pendingCount = storage.pendingAssignmentsCount;
        final overdueCount = storage.overdueAssignmentsCount;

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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$pendingCount Pending • $overdueCount Overdue',
                            style: TextStyle(
                              fontSize: 13,
                              color: context.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Assignments',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: context.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddAssignmentScreen(),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add,
                          size: 17,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Add Task',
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
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFilterChip('All'),
                      _buildFilterChip('Pending'),
                      _buildFilterChip('In Progress'),
                      _buildFilterChip('Overdue'),
                      _buildFilterChip('Completed'),
                      _buildFilterChip('Low Priority'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (visible.isEmpty)
                    _buildEmptyFilterState(context)
                  else
                    ...visible.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildAssignmentCard(item),
                      ),
                    ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: 2,
            onTap: _onNavTap,
          ),
        );
      },
    );
  }

  Widget _buildEmptyFilterState(BuildContext context) {
    final isDark = context.isDark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.primaryLight.withValues(alpha: 0.2)
                    : AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: 40,
                color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No assignments yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Add your upcoming coursework, lab reports, and project deadlines to stay on track this semester.',
                style: TextStyle(
                  fontSize: 14.5,
                  color: context.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddAssignmentScreen(),
                ),
              ),
              icon: const Icon(Icons.add, color: Colors.white, size: 19),
              label: const Text(
                'Add First Assignment',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isDark = context.isDark;
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primaryLight : AppColors.primarySoft)
              : context.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.primaryLight : AppColors.primarySoft)
                : context.borderColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (isDark ? AppColors.darkBackground : const Color(0xFF3730A3))
                : context.textPrimary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  ({
    IconData icon,
    Color iconColor,
    Color statusColor,
    Color statusBg,
  }) _statusStyle(Assignment item, bool isDark) {
    if (item.isCompleted || item.status == 'Completed') {
      return (
        icon: Icons.check_circle_rounded,
        iconColor: AppColors.success,
        statusColor: isDark ? const Color(0xFF86EFAC) : AppColors.successDark,
        statusBg: isDark
            ? AppColors.success.withValues(alpha: 0.22)
            : AppColors.successSoft,
      );
    }
    if (item.status == 'Overdue') {
      return (
        icon: Icons.error_outline_rounded,
        iconColor: AppColors.danger,
        statusColor: isDark ? const Color(0xFFFCA5A5) : AppColors.dangerDark,
        statusBg: isDark
            ? AppColors.danger.withValues(alpha: 0.22)
            : AppColors.dangerSoft,
      );
    }
    if (item.status == 'In Progress') {
      return (
        icon: Icons.pending_outlined,
        iconColor: context.primaryColor,
        statusColor: isDark ? const Color(0xFFFCD34D) : AppColors.warningDark,
        statusBg: isDark
            ? AppColors.warning.withValues(alpha: 0.22)
            : AppColors.warningSoft,
      );
    }
    return (
      icon: Icons.radio_button_unchecked_rounded,
      iconColor: context.textSecondary,
      statusColor: isDark ? AppColors.primaryLight : const Color(0xFF3730A3),
      statusBg: isDark
          ? AppColors.primaryLight.withValues(alpha: 0.22)
          : const Color(0xFFE8E7FF),
    );
  }

  Widget _buildAssignmentCard(Assignment item) {
    final isDark = context.isDark;
    final isCompleted = item.isCompleted;
    final isOverdue = !isCompleted && item.status == 'Overdue';
    final style = _statusStyle(item, isDark);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AssignmentDetailsScreen(
            assignmentId: item.id,
            courseCode: item.courseCode,
            title: item.title,
            description: item.notes.isNotEmpty
                ? item.notes
                : 'Complete and submit ${item.title} before the due date.',
            dueDateText: item.dueDate,
            priority: '${item.priority} Priority',
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isOverdue
                ? (isDark ? const Color(0xFF991B1B) : const Color(0xFFFCA5A5))
                : context.borderColor,
          ),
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
        child: Column(
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => LocalStorageService.instance
                      .toggleAssignmentCompletion(item.id),
                  child: Icon(
                    style.icon,
                    color: style.iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${item.courseCode} • Due ${item.dueDate}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: style.statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.status,
                    style: TextStyle(
                      color: style.statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (!isCompleted) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Priority: ${item.priority}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'View Details',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
