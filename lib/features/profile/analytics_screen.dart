import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../services/local_storage_service.dart';
import '../../services/study_ml_service.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final totalTasks = storage.assignments.length;
        final doneTasks = storage.completedAssignmentsCount;
        final pct = totalTasks == 0
            ? 0
            : ((doneTasks / totalTasks) * 100).round();
        final subtitle = '$doneTasks of $totalTasks done';
        final weeklyHours = storage.totalStudiedHoursThisWeek.toStringAsFixed(1);
        final mlPrediction = StudyMlService.instance.predictFromStorage(storage);

        final subjectTotals = <String, int>{};
        for (final s in storage.studySessions) {
          subjectTotals[s.courseCode] =
              (subjectTotals[s.courseCode] ?? 0) + s.targetMinutes;
        }
        final subjectEntries = subjectTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final maxSubjectMins = subjectEntries.isEmpty
            ? 60
            : subjectEntries.first.value.clamp(60, 10000);
        final totalHoursNum = storage.totalStudiedHoursThisWeek;
        final baseBar = totalHoursNum <= 0
            ? 0.06
            : (totalHoursNum / 8.0).clamp(0.15, 0.95);

        return Scaffold(
          backgroundColor: context.bgColor,
          appBar: AppBar(
            backgroundColor: context.bgColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: CircularIconButton(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            title: Text(
              'Progress & Analytics',
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            centerTitle: false,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context: context,
                          label: 'Task Completion',
                          value: '$pct%',
                          valueColor: isDark
                              ? AppColors.accentTealLight
                              : const Color(0xFF064E3B),
                          subtitle: subtitle,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildStatCard(
                          context: context,
                          label: 'Weekly Goal',
                          value: '$weeklyHours hrs',
                          valueColor: context.primaryColor,
                          subtitle: 'Target: 8.0 hrs',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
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
                              'Weekly Study Hours',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: context.textPrimary,
                              ),
                            ),
                            Text(
                              'This Week',
                              style: TextStyle(
                                fontSize: 13,
                                color: context.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _buildBar(context, 'M', totalHoursNum <= 0 ? 0.06 : (baseBar * 0.7).clamp(0.1, 1.0), isMuted: totalHoursNum <= 0),
                            _buildBar(context, 'T', totalHoursNum <= 0 ? 0.06 : (baseBar * 0.9).clamp(0.1, 1.0), isMuted: totalHoursNum <= 0),
                            _buildBar(context, 'W', totalHoursNum <= 0 ? 0.06 : (baseBar * 0.55).clamp(0.1, 1.0), isMuted: totalHoursNum <= 0),
                            _buildBar(context, 'T', totalHoursNum <= 0 ? 0.06 : (baseBar * 1.0).clamp(0.1, 1.0), isMuted: totalHoursNum <= 0),
                            _buildBar(context, 'F', totalHoursNum <= 0 ? 0.06 : (baseBar * 0.8).clamp(0.1, 1.0), isHighlighted: totalHoursNum > 0, isMuted: totalHoursNum <= 0),
                            _buildBar(context, 'S', totalHoursNum <= 0 ? 0.06 : (baseBar * 0.3).clamp(0.1, 1.0), isMuted: true),
                            _buildBar(context, 'S', totalHoursNum <= 0 ? 0.06 : (baseBar * 0.3).clamp(0.1, 1.0), isMuted: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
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
                        Text(
                          'Subject Breakdown',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (subjectEntries.isEmpty)
                          Text(
                            'No study sessions logged yet. Start a focus session to see subject progress.',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: context.textSecondary,
                            ),
                          )
                        else
                          ...List.generate(subjectEntries.length.clamp(0, 4), (i) {
                            final entry = subjectEntries[i];
                            final hrs = entry.value ~/ 60;
                            final mins = entry.value % 60;
                            final labelTime = hrs > 0 ? '${hrs}h ${mins}m' : '${mins}m';
                            final colors = [
                              context.primaryColor,
                              isDark ? const Color(0xFFA78BFA) : AppColors.accentPurple,
                              isDark ? AppColors.accentTealLight : AppColors.accentTeal,
                              AppColors.warning,
                            ];
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: i < subjectEntries.length.clamp(0, 4) - 1
                                    ? 18
                                    : 0,
                              ),
                              child: _buildSubjectProgress(
                                context,
                                entry.key,
                                labelTime,
                                (entry.value / maxSubjectMins).clamp(0.1, 1.0),
                                colors[i % colors.length],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildMlInsightCard(context, mlPrediction, isDark),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMlInsightCard(
    BuildContext context,
    StudyMlPrediction prediction,
    bool isDark,
  ) {
    final badgeBg = prediction.riskLabel == 'High Readiness'
        ? (isDark
              ? AppColors.success.withValues(alpha: 0.22)
              : AppColors.successSoft)
        : (isDark
              ? AppColors.warning.withValues(alpha: 0.22)
              : AppColors.warningSoft);
    final badgeFg = prediction.riskLabel == 'High Readiness'
        ? (isDark ? const Color(0xFF86EFAC) : AppColors.successDark)
        : (isDark ? const Color(0xFFFCD34D) : AppColors.warningDark);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF232B45) : const Color(0xFFECEBFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? AppColors.primaryLight.withValues(alpha: 0.35)
              : const Color(0xFFDAD7FF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_graph_rounded,
                      size: 19,
                      color: context.primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'On-Device ML Exam Forecast',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                        ),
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
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  prediction.riskLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${prediction.readinessPercent}%',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: context.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Predicted Readiness (${prediction.prioritySubject})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      prediction.recommendationText,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _buildStatCard({
    required BuildContext context,
    required String label,
    required String value,
    required Color valueColor,
    required String subtitle,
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
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: context.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(
    BuildContext context,
    String day,
    double heightFactor, {
    bool isHighlighted = false,
    bool isMuted = false,
  }) {
    final isDark = context.isDark;
    final barColor = isHighlighted
        ? context.primaryColor
        : (isMuted
              ? context.dividerColor
              : (isDark
                    ? AppColors.primaryLight.withValues(alpha: 0.25)
                    : AppColors.primarySoft));

    return Column(
      children: [
        Container(
          width: 26,
          height: 118,
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 26,
            height: 118 * heightFactor,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: TextStyle(
            fontSize: 12.5,
            color: isHighlighted ? context.primaryColor : context.textSecondary,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectProgress(
    BuildContext context,
    String subject,
    String time,
    double progress,
    Color progressColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              subject,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: context.textPrimary,
              ),
            ),
            Text(
              time,
              style: TextStyle(
                fontSize: 13,
                color: context.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: context.dividerColor,
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
          ),
        ),
      ],
    );
  }
}
