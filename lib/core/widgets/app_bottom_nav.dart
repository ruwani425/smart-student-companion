import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Shared 5-tab bottom navigation bar used across top-level app screens.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final items = [
      (
        icon: currentIndex == 0 ? Icons.home_rounded : Icons.home_outlined,
        label: 'Home',
      ),
      (
        icon: currentIndex == 1
            ? Icons.view_week_rounded
            : Icons.view_week_outlined,
        label: 'Timetable',
      ),
      (
        icon: currentIndex == 2
            ? Icons.check_circle_rounded
            : Icons.check_circle_outline_rounded,
        label: 'Tasks',
      ),
      (
        icon: currentIndex == 3
            ? Icons.calendar_month_rounded
            : Icons.calendar_today_outlined,
        label: 'Calendar',
      ),
      (icon: Icons.menu_rounded, label: 'More'),
    ];

    final activePillColor = isDark
        ? AppColors.primaryLight
        : AppColors.primarySoft;
    final activeIconColor = isDark
        ? AppColors.darkBackground
        : AppColors.primaryDark;
    final activeTextColor = isDark ? AppColors.primaryLight : AppColors.primary;

    return Container(
      decoration: BoxDecoration(
        color: context.navBgColor,
        border: Border(top: BorderSide(color: context.dividerColor)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final selected = i == currentIndex;
            final item = items[i];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? activePillColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      item.icon,
                      size: 20,
                      color: selected ? activeIconColor : context.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      color: selected ? activeTextColor : context.textSecondary,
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
