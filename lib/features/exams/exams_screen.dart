import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/exam.dart';
import '../../services/local_storage_service.dart';
import 'add_exam_screen.dart';
import 'exam_details_screen.dart';

class ExamsScreen extends StatelessWidget {
  const ExamsScreen({super.key});

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours > 0 && mins > 0) return '${hours}h ${mins}m duration';
    if (hours > 0) return '${hours}h duration';
    return '${mins}m duration';
  }

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final exams = storage.exams;
        return Scaffold(
          backgroundColor: context.bgColor,
          appBar: AppBar(
            backgroundColor: context.bgColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            leadingWidth: 60,
            titleSpacing: 4,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: CircularIconButton(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Examinations',
                style: TextStyle(
                  color: context.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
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
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: exams.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.quiz_outlined,
                            size: 36,
                            color: context.primaryColor,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No upcoming examinations',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: context.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: List.generate(exams.length, (i) {
                        final exam = exams[i];
                        final isMath = exam.courseCode.startsWith('MATH');
                        final preparedPct =
                            (exam.preparationProgress * 100).round();
                        final shortDate = exam.date.replaceAll(', 2026', '');
                        final isWellPrepared = exam.preparationProgress >= 0.85;

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: i < exams.length - 1 ? 16 : 0,
                          ),
                          child: _buildExamCard(
                            context: context,
                            exam: exam,
                            courseColor: isMath
                                ? (isDark
                                      ? const Color(0xFFC084FC)
                                      : const Color(0xFF581C87))
                                : context.primaryColor,
                            date: '$shortDate • ${exam.startTime}',
                            duration: _formatDuration(exam.durationMinutes),
                            prepared: '$preparedPct% Prepared',
                            preparedIcon: isWellPrepared
                                ? Icons.check_circle_outline_rounded
                                : Icons.trending_up_rounded,
                            preparedColor: isWellPrepared
                                ? (isDark
                                      ? AppColors.accentTealLight
                                      : AppColors.accentTeal)
                                : (isDark
                                      ? const Color(0xFFFBBF24)
                                      : const Color(0xFFD97706)),
                            daysLeft: exam.id == 'e2'
                                ? '9 days left'
                                : (exam.id == 'e1' ? '4 days left' : 'Upcoming'),
                            daysColor: isMath
                                ? (isDark
                                      ? const Color(0xFFD8B4FE)
                                      : const Color(0xFF5B21B6))
                                : (isDark
                                      ? const Color(0xFFFCA5A5)
                                      : AppColors.dangerDark),
                            daysBgColor: isMath
                                ? (isDark
                                      ? AppColors.accentPurple.withValues(
                                          alpha: 0.22,
                                        )
                                      : AppColors.accentPurpleSoft)
                                : (isDark
                                      ? AppColors.danger.withValues(
                                          alpha: 0.22,
                                        )
                                      : AppColors.dangerSoft),
                          ),
                        );
                      }),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildExamCard({
    required BuildContext context,
    required Exam exam,
    required Color courseColor,
    required String date,
    required String duration,
    required String prepared,
    required IconData preparedIcon,
    required Color preparedColor,
    required String daysLeft,
    required Color daysColor,
    required Color daysBgColor,
  }) {
    final isDark = context.isDark;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ExamDetailsScreen(examId: exam.id)),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(20),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${exam.courseCode} • ${exam.examType}',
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
              exam.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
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
                        context.textSecondary,
                        date,
                        context.textSecondary,
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        Icons.location_on_outlined,
                        context.textSecondary,
                        exam.location,
                        context.textSecondary,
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
                        context.textSecondary,
                        duration,
                        context.textSecondary,
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        preparedIcon,
                        preparedColor,
                        prepared,
                        context.textSecondary,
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
