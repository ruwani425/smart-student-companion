import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/lecture.dart';
import '../../services/local_storage_service.dart';
import 'add_lecture_screen.dart';

class LectureDetailsScreen extends StatelessWidget {
  final String? lectureId;

  const LectureDetailsScreen({super.key, this.lectureId});

  Lecture? _resolveLecture(LocalStorageService storage) {
    if (lectureId != null) {
      for (final l in storage.lectures) {
        if (l.id == lectureId) return l;
      }
    }
    return storage.lectures.isNotEmpty ? storage.lectures.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final lecture = _resolveLecture(storage);
        final isDark = context.isDark;
        final cardShadow = isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ];

        final badgeText = lecture != null
            ? '${lecture.code} • Computer Science'
            : 'CS 202 • Computer Science';
        final title = lecture != null && lecture.id != 'l1'
            ? lecture.title
            : 'Data Structures & Algorithms';
        final description = (lecture != null && lecture.description.isNotEmpty)
            ? lecture.description
            : 'Weekly lecture covering AVL trees, red-black tree rotations, and amortized complexity analysis.';
        final schedule = lecture != null
            ? 'Every ${lecture.dayOfWeek} • ${lecture.timeRange}'
            : 'Every Friday • 10:00 – 11:30 AM';
        final location = lecture != null && lecture.id != 'l1'
            ? lecture.location
            : 'Engineering Hall, Room 304';
        final lecturer = lecture?.lecturer ?? 'Prof. Sarah Jenkins';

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
              'Lecture Details',
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            centerTitle: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: CircularIconButton(
                    icon: Icons.edit_outlined,
                    iconSize: 19,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddLectureScreen(existingLecture: lecture),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: context.borderColor),
                            boxShadow: cardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryLight
                                          .withValues(alpha: 0.2)
                                      : AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  badgeText,
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.primaryLight
                                        : AppColors.primaryDark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: context.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: context.textSecondary,
                                  height: 1.5,
                                ),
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
                            boxShadow: cardShadow,
                          ),
                          child: Column(
                            children: [
                              _DetailRow(
                                icon: Icons.access_time_rounded,
                                label: 'Schedule',
                                value: schedule,
                              ),
                              const SizedBox(height: 20),
                              _DetailRow(
                                icon: Icons.location_on_outlined,
                                label: 'Location',
                                value: location,
                              ),
                              const SizedBox(height: 20),
                              _DetailRow(
                                icon: Icons.person_outline_rounded,
                                label: 'Lecturer',
                                value: lecturer,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        if (lecture != null) {
                          await storage.deleteLecture(lecture.id);
                        }
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Lecture deleted')),
                        );
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: isDark
                            ? const Color(0xFFFCA5A5)
                            : AppColors.dangerDark,
                        size: 19,
                      ),
                      label: Text(
                        'Delete Lecture',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? const Color(0xFFFCA5A5)
                              : AppColors.dangerDark,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.dangerDark.withValues(alpha: 0.25)
                            : AppColors.dangerSurface,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: context.primaryColor, size: 21),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  color: context.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
