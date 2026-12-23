import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/study_session.dart';
import '../../services/local_storage_service.dart';
import '../../services/study_ml_service.dart';
import 'add_study_session_screen.dart';
import 'study_planner_screen.dart';

class StudyPlannerMainScreen extends StatelessWidget {
  const StudyPlannerMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final planned = storage.studySessions
            .where((s) => !s.isCompleted)
            .toList();
        final completed = storage.studySessions
            .where((s) => s.isCompleted)
            .toList();

        final completedMins = completed.fold<int>(
          0,
          (sum, s) => sum + s.targetMinutes,
        );
        final dailyHours = (completedMins / 60.0).toStringAsFixed(1);
        final dailyGoalHours = storage.profile.dailyStudyGoalHours;
        final dailyTargetDisplay = dailyGoalHours.clamp(1, 24).toDouble();
        final dailyProgress = (completedMins / (dailyTargetDisplay * 60)).clamp(
          0.0,
          1.0,
        );

        final weeklyDone = storage.totalStudiedHoursThisWeek;
        final weeklyStr = weeklyDone.toStringAsFixed(1);
        final mlPrediction = StudyMlService.instance.predictFromStorage(storage);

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
                'Study Planner',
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
                      MaterialPageRoute(
                        builder: (_) => const AddStudySessionScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 16, color: Colors.white),
                    label: const Text(
                      'Plan Session',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildGoalCard(
                          context: context,
                          label: 'Daily Goal',
                          value: '$dailyHours / ${dailyTargetDisplay.toStringAsFixed(1)}h',
                          progress: dailyProgress,
                          barColor: context.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildGoalCard(
                          context: context,
                          label: 'Weekly Target',
                          value: '$weeklyStr / 8.0h',
                          progress: (weeklyDone / 8.0).clamp(0.0, 1.0),
                          barColor: isDark
                              ? AppColors.accentTealLight
                              : AppColors.accentTeal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primaryLight.withValues(alpha: 0.14)
                          : AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark
                            ? AppColors.primaryLight.withValues(alpha: 0.3)
                            : const Color(0xFFDAD7FF),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.psychology_outlined,
                          color: context.primaryColor,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ML Recommendation • ${mlPrediction.recommendedMinutes} min Focus',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: context.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mlPrediction.recommendationText,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Planned Sessions',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (planned.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Text(
                        'No planned study sessions yet. Tap + Plan Session to add one.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: context.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...List.generate(planned.length, (i) {
                      final session = planned[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i < planned.length - 1 ? 12 : 0,
                        ),
                        child: _buildPlannedSessionCard(
                          context: context,
                          session: session,
                          isPrimary: i == 0,
                        ),
                      );
                    }),
                  if (completed.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Completed Today',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(completed.length, (i) {
                      final session = completed[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i < completed.length - 1 ? 10 : 0,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: context.borderColor),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.02,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.success,
                                size: 22,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      session.topic,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.bold,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${session.courseCode} • ${session.targetMinutes} min completed',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: context.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.success.withValues(
                                          alpha: 0.22,
                                        )
                                      : AppColors.successSoft,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Done',
                                  style: TextStyle(
                                    color: isDark
                                        ? const Color(0xFF86EFAC)
                                        : AppColors.successDark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _buildGoalCard({
    required BuildContext context,
    required String label,
    required String value,
    required double progress,
    required Color barColor,
  }) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.all(16),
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
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: context.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: context.dividerColor,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlannedSessionCard({
    required BuildContext context,
    required StudySession session,
    required bool isPrimary,
  }) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.all(18),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.topic,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${session.courseCode} • ${session.targetMinutes} min • ${session.startTime}',
                      style: TextStyle(
                        fontSize: 13,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.accentPurple.withValues(alpha: 0.22)
                      : AppColors.accentPurpleSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Planned',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFD8B4FE)
                        : const Color(0xFF581C87),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: isPrimary
                ? ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            StudyPlannerScreen(sessionId: session.id),
                      ),
                    ),
                    icon: const Icon(
                      Icons.play_arrow_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Start Focus',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            StudyPlannerScreen(sessionId: session.id),
                      ),
                    ),
                    icon: Icon(
                      Icons.play_arrow_outlined,
                      size: 18,
                      color: context.primaryColor,
                    ),
                    label: Text(
                      'Start Focus',
                      style: TextStyle(
                        color: context.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: context.surfaceColor,
                      side: BorderSide(color: context.borderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
