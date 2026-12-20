import 'package:material_ui/material_ui.dart';

import '../calendar/add_reminder_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color _bgLight = Color(0xFFF8FAFC);
  static const Color _borderLight = Color(0xFFE2E8F0);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _primaryIndigo = Color(0xFF4F46E5);

  final List<bool> _unread = [true, true, false];

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _unread.length; i++) {
        _unread[i] = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        backgroundColor: _bgLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: _borderLight),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: _textPrimary,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'Mark All Read',
                style: TextStyle(
                  color: _primaryIndigo,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              _buildNotificationCard(
                index: 0,
                icon: Icons.access_time_rounded,
                iconBgColor: const Color(0xFFE0DCFF),
                iconColor: const Color(0xFF1E1B4B),
                category: 'Lecture • 15m ago',
                categoryColor: _primaryIndigo,
                title: 'Data Structures starts at 10:00 AM',
                subtitle: 'Eng. Hall, Room 304',
              ),
              const SizedBox(height: 14),
              _buildNotificationCard(
                index: 1,
                icon: Icons.assignment_late_outlined,
                iconBgColor: const Color(0xFFFDF0D5),
                iconColor: const Color(0xFF78350F),
                category: 'Assignment • 1h ago',
                categoryColor: const Color(0xFF78350F),
                title: 'Operating Systems Lab 3 due tomorrow',
                subtitle: 'CS 301 • 11:59 PM local deadline',
              ),
              const SizedBox(height: 14),
              _buildNotificationCard(
                index: 2,
                icon: Icons.quiz_outlined,
                iconBgColor: const Color(0xFFFDE8E8),
                iconColor: const Color(0xFF991B1B),
                category: 'Exam • Yesterday',
                categoryColor: _textSecondary,
                title: 'Algorithms Final in 4 days',
                subtitle: 'Dec 22 • Main Hall B',
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddReminderScreen()),
        ),
        backgroundColor: _primaryIndigo,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 26),
      ),
    );
  }

  Widget _buildNotificationCard({
    required int index,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String category,
    required Color categoryColor,
    required String title,
    required String subtitle,
  }) {
    final isUnread = _unread[index];
    return GestureDetector(
      onTap: () => setState(() => _unread[index] = false),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isUnread ? const Color(0xFFDAD7FF) : _borderLight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 12,
                          color: categoryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (isUnread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: _primaryIndigo,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12.5, color: _textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
