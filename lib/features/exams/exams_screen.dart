import 'package:material_ui/material_ui.dart';

import 'add_exam_screen.dart';
import 'exam_details_screen.dart';

class ExamsScreen extends StatelessWidget {
  const ExamsScreen({super.key});

  static const Color _bgLight = Color(0xFFF8FAFC);
  static const Color _borderLight = Color(0xFFE2E8F0);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _primaryIndigo = Color(0xFF4F46E5);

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
          'Examinations',
          style: TextStyle(
            color: _textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 19.5,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddExamScreen()),
                ),
                icon: const Icon(Icons.add, size: 17, color: Colors.white),
                label: const Text(
                  'Add Exam',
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
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              _buildExamCard(
                context: context,
                course: 'CS 202 • Written Final',
                courseColor: _primaryIndigo,
                title: 'Algorithms & Complexity',
                date: 'Dec 22 • 09:00 AM',
                duration: '2h 30m duration',
                location: 'Main Hall B',
                prepared: '75% Prepared',
                preparedIcon: Icons.trending_up_rounded,
                preparedColor: const Color(0xFFD97706),
                daysLeft: '4 days left',
                daysColor: const Color(0xFF991B1B),
                daysBgColor: const Color(0xFFFEE2E2),
              ),
              const SizedBox(height: 16),
              _buildExamCard(
                context: context,
                course: 'MATH 204 • Midterm Retake',
                courseColor: const Color(0xFF581C87),
                title: 'Linear Algebra',
                date: 'Dec 27 • 01:00 PM',
                duration: '1h 45m duration',
                location: 'Science 112',
                prepared: '90% Prepared',
                preparedIcon: Icons.check_circle_outline_rounded,
                preparedColor: const Color(0xFF0D9488),
                daysLeft: '9 days left',
                daysColor: const Color(0xFF5B21B6),
                daysBgColor: const Color(0xFFF3E8FF),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExamCard({
    required BuildContext context,
    required String course,
    required Color courseColor,
    required String title,
    required String date,
    required String duration,
    required String location,
    required String prepared,
    required IconData preparedIcon,
    required Color preparedColor,
    required String daysLeft,
    required Color daysColor,
    required Color daysBgColor,
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ExamDetailsScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
                  course,
                  style: TextStyle(
                    color: courseColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: daysBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    daysLeft,
                    style: TextStyle(
                      color: daysColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow(
                        Icons.calendar_today_outlined,
                        _textSecondary,
                        date,
                        _textSecondary,
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        Icons.location_on_outlined,
                        _textSecondary,
                        location,
                        _textSecondary,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow(
                        Icons.schedule_rounded,
                        _textSecondary,
                        duration,
                        _textSecondary,
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        preparedIcon,
                        preparedColor,
                        prepared,
                        _textSecondary,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _infoRow(
    IconData icon,
    Color iconColor,
    String text,
    Color textColor, {
    bool bold = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: textColor,
              fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
