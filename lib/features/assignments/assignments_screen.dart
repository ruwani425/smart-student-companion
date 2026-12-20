import 'package:material_ui/material_ui.dart';

import '../../screens/home_screen.dart';
import '../calendar/calendar_screen.dart';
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
  static const Color _bgLight = Color(0xFFF8FAFC);
  static const Color _borderLight = Color(0xFFE2E8F0);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _primaryIndigo = Color(0xFF4F46E5);

  String _selectedFilter = 'All';

  static const List<Map<String, dynamic>> _assignments = [
    {
      'title': 'Calculus Problem Set 5',
      'courseCode': 'MATH 204',
      'subtitle': 'MATH 204 • Due Dec 17',
      'dueDate': 'Dec 17, 11:59 PM',
      'priority': 'Priority: High',
      'priorityLevel': 'High Priority',
      'status': 'Overdue',
      'statusColor': Color(0xFF991B1B),
      'statusBg': Color(0xFFFEE2E2),
      'borderColor': Color(0xFFFCA5A5),
      'icon': Icons.error_outline_rounded,
      'iconColor': Color(0xFFDC2626),
      'isCompleted': false,
    },
    {
      'title': 'Operating Systems Lab 3',
      'courseCode': 'CS 301 • Operating Systems',
      'subtitle': 'CS 301 • Due Tomorrow, 11:59 PM',
      'dueDate': 'Dec 19, 11:59 PM',
      'priority': 'Priority: High',
      'priorityLevel': 'High Priority',
      'status': 'In Progress',
      'statusColor': Color(0xFF92400E),
      'statusBg': Color(0xFFFEF3C7),
      'borderColor': Color(0xFFE2E8F0),
      'icon': Icons.pending_outlined,
      'iconColor': Color(0xFF4F46E5),
      'isCompleted': false,
    },
    {
      'title': 'Database Schema Essay',
      'courseCode': 'CS 240 • Database Systems',
      'subtitle': 'CS 240 • Due Dec 21',
      'dueDate': 'Dec 21, 11:59 PM',
      'priority': 'Priority: Medium',
      'priorityLevel': 'Medium Priority',
      'status': 'Pending',
      'statusColor': Color(0xFF3730A3),
      'statusBg': Color(0xFFE8E7FF),
      'borderColor': Color(0xFFE2E8F0),
      'icon': Icons.radio_button_unchecked_rounded,
      'iconColor': Color(0xFF64748B),
      'isCompleted': false,
    },
    {
      'title': 'Algorithm Proof Worksheet',
      'courseCode': 'CS 202 • Algorithms',
      'subtitle': 'CS 202 • Submitted Dec 15',
      'dueDate': 'Dec 15, 11:59 PM',
      'priority': '',
      'priorityLevel': 'Low Priority',
      'status': 'Completed',
      'statusColor': Color(0xFF166534),
      'statusBg': Color(0xFFDCFCE7),
      'borderColor': Color(0xFFE2E8F0),
      'icon': Icons.check_circle_rounded,
      'iconColor': Color(0xFF10B981),
      'isCompleted': true,
    },
  ];

  List<Map<String, dynamic>> get _filteredAssignments {
    if (_selectedFilter == 'All') return _assignments;
    if (_selectedFilter == 'Low Priority') {
      return _assignments
          .where((a) => a['priorityLevel'] == 'Low Priority')
          .toList();
    }
    return _assignments
        .where((a) => a['status'] == _selectedFilter)
        .toList();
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
    final visible = _filteredAssignments;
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
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '3 Pending • 1 Overdue',
                        style: TextStyle(
                          fontSize: 13,
                          color: _textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Assignments',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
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
                    icon: const Icon(Icons.add, size: 17, color: Colors.white),
                    label: const Text(
                      'Add Task',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryIndigo,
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
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE0DCFF) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFE0DCFF) : _borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF3730A3) : _textPrimary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildAssignmentCard(Map<String, dynamic> item) {
    final isCompleted = item['isCompleted'] as bool;
    final priority = item['priority'] as String;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AssignmentDetailsScreen(
            courseCode: item['courseCode'] as String,
            title: item['title'] as String,
            dueDateText: item['dueDate'] as String,
            priority: item['priorityLevel'] as String,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: item['borderColor'] as Color),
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
            Row(
              children: [
                Icon(
                  item['icon'] as IconData,
                  color: item['iconColor'] as Color,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title'] as String,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item['subtitle'] as String,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _textSecondary,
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
                    color: item['statusBg'] as Color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item['status'] as String,
                    style: TextStyle(
                      color: item['statusColor'] as Color,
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
                    priority,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: _textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Text(
                    'View Details',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: _primaryIndigo,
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

  Widget _buildBottomNavBar() {
    const items = [
      (icon: Icons.home_outlined, label: 'Home'),
      (icon: Icons.view_week_outlined, label: 'Timetable'),
      (icon: Icons.check_circle_rounded, label: 'Tasks'),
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
            final selected = i == 2;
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
