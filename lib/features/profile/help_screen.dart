import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<({IconData icon, String title, String description})>
      _guides = [
    (
      icon: Icons.view_week_outlined,
      title: 'Managing Your Timetable',
      description:
          "Open the Timetable tab to view classes by day. Tap '+ Add Lecture' to schedule a new lecture with room and lecturer details.",
    ),
    (
      icon: Icons.check_circle_outline_rounded,
      title: 'Tracking Assignments',
      description:
          'Use the Tasks tab to filter assignments by Pending, In Progress, Overdue, or Completed. Tap any task to view details or delete it.',
    ),
    (
      icon: Icons.timer_outlined,
      title: 'Study Planner & Focus Mode',
      description:
          "Plan study blocks in Study Planner and tap 'Start Focus' to run the 45-minute countdown timer with Pause, Resume, and End controls.",
    ),
    (
      icon: Icons.description_outlined,
      title: 'Course Notes & Search',
      description:
          'Open Notes from the More menu to search by title or subject, pin important cheat sheets, or create new local study notes.',
    ),
    (
      icon: Icons.dark_mode_outlined,
      title: 'Dark Mode & Local Backup',
      description:
          "Switch between Light and Dark themes in More or Settings. Use 'Export Local Backup' in Settings to save a local JSON archive.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final bannerText = isDark ? context.textPrimary : AppColors.primaryDark;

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
          'Help & User Guide',
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 19.5,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick start banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.primaryLight.withValues(alpha: 0.14)
                      : const Color(0xFFECEBFF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? AppColors.primaryLight.withValues(alpha: 0.3)
                        : const Color(0xFFD4D0FB),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? context.surfaceColor : Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.help_outline_rounded,
                        color: context.primaryColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick Start Guide',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.bold,
                              color: bannerText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Everything you need to organize your semester offline.',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: bannerText,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'How to Use Smart Student Companion',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: context.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              ..._guides.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    width: double.infinity,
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.primaryLight.withValues(alpha: 0.18)
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            item.icon,
                            color: context.primaryColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: context.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.description,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: context.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
