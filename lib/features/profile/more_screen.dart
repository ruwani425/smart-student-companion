import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/profile_avatar.dart';
import '../../services/local_storage_service.dart';
import '../assignments/assignments_screen.dart';
import '../assistant/study_assistant_screen.dart';
import '../calendar/calendar_screen.dart';
import '../dashboard/home_screen.dart';
import '../exams/exams_screen.dart';
import '../notes/notes_screen.dart';
import '../study_planner/study_planner_main_screen.dart';
import '../timetable/timetable_screen.dart';
import 'about_screen.dart';
import 'analytics_screen.dart';
import 'help_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import 'student_profile_screen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  void _onNavTap(int index) {
    if (index == 4) return;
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
      case 2:
        target = const AssignmentsScreen();
        break;
      case 3:
        target = const CalendarScreen();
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
    final isDark = context.isDark;
    final bgColor = context.bgColor;
    final surfaceColor = context.surfaceColor;
    final borderColor = context.borderColor;
    final textPrimary = context.textPrimary;
    final textSecondary = context.textSecondary;
    final dividerColor = context.dividerColor;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final profile = storage.profile;
        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'More',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StudentProfileScreen(),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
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
                          ProfileAvatar(
                            profile: profile,
                            size: 54,
                            fallbackBgColor: isDark
                                ? AppColors.darkDivider
                                : AppColors.primarySurface,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.name,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  profile.major.trim().isEmpty
                                      ? profile.academicYear
                                      : '${profile.major} • ${profile.academicYear}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: textSecondary,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Academic Tools',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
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
                        _buildMenuItem(
                          icon: Icons.auto_awesome_rounded,
                          iconColor: context.primaryColor,
                          title: 'AI Study Assistant',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const StudyAssistantScreen(),
                            ),
                          ),
                        ),
                        _buildDivider(dividerColor),
                        _buildMenuItem(
                          icon: Icons.timer_outlined,
                          iconColor: context.primaryColor,
                          title: 'Study Planner & Focus',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const StudyPlannerMainScreen(),
                            ),
                          ),
                        ),
                        _buildDivider(dividerColor),
                        _buildMenuItem(
                          icon: Icons.description_outlined,
                          iconColor: isDark
                              ? const Color(0xFFA78BFA)
                              : AppColors.accentPurple,
                          title: 'Notes',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotesScreen(),
                            ),
                          ),
                        ),
                        _buildDivider(dividerColor),
                        _buildMenuItem(
                          icon: Icons.quiz_outlined,
                          iconColor: isDark
                              ? const Color(0xFFF87171)
                              : AppColors.danger,
                          title: 'Exams',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ExamsScreen(),
                            ),
                          ),
                        ),
                        _buildDivider(dividerColor),
                        _buildMenuItem(
                          icon: Icons.bar_chart_rounded,
                          iconColor: isDark
                              ? AppColors.accentTealLight
                              : AppColors.accentTeal,
                          title: 'Progress & Analytics',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AnalyticsScreen(),
                            ),
                          ),
                        ),
                        _buildDivider(dividerColor),
                        _buildMenuItem(
                          icon: Icons.notifications_none_rounded,
                          iconColor: isDark
                              ? const Color(0xFFFBBF24)
                              : AppColors.warning,
                          title: 'Notifications',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Preferences',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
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
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isDark
                                    ? Icons.dark_mode_rounded
                                    : Icons.dark_mode_outlined,
                                color: isDark
                                    ? AppColors.primaryLight
                                    : const Color(0xFF475569),
                                size: 21,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  'Dark Mode',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                              ValueListenableBuilder<ThemeMode>(
                                valueListenable: ThemeController.instance,
                                builder: (context, mode, _) {
                                  return Switch(
                                    value: mode == ThemeMode.dark,
                                    onChanged:
                                        ThemeController.instance.setDarkMode,
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: context.primaryColor,
                                    inactiveThumbColor: Colors.white,
                                    inactiveTrackColor: AppColors.border,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        _buildDivider(dividerColor),
                        _buildMenuItem(
                          icon: Icons.settings_outlined,
                          iconColor: isDark
                              ? AppColors.darkTextSecondary
                              : const Color(0xFF475569),
                          title: 'Settings & Local Backup',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                        _buildDivider(dividerColor),
                        _buildMenuItem(
                          icon: Icons.help_outline_rounded,
                          iconColor: context.primaryColor,
                          title: 'Help & User Guide',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HelpScreen(),
                            ),
                          ),
                        ),
                        _buildDivider(dividerColor),
                        _buildMenuItem(
                          icon: Icons.info_outline_rounded,
                          iconColor: isDark
                              ? AppColors.accentTealLight
                              : AppColors.accentTeal,
                          title: 'About App',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AboutScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: 4,
            onTap: _onNavTap,
          ),
        );
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: context.textSecondary,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(Color color) {
    return Divider(
      height: 1,
      thickness: 1,
      color: color,
      indent: 50,
    );
  }
}
