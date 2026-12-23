import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/reminder_item.dart';
import '../../services/local_storage_service.dart';
import '../calendar/add_reminder_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  ({IconData icon, Color iconBg, Color iconColor, Color categoryColor})
      _styleForReminder(ReminderItem item, bool isDark, BuildContext context) {
    if (item.category.startsWith('Assignment')) {
      return (
        icon: Icons.assignment_late_outlined,
        iconBg: isDark
            ? AppColors.warning.withValues(alpha: 0.22)
            : AppColors.warningSoft,
        iconColor: isDark ? const Color(0xFFFCD34D) : AppColors.warningDark,
        categoryColor: isDark ? const Color(0xFFFCD34D) : AppColors.warningDark,
      );
    }
    if (item.category.startsWith('Exam')) {
      return (
        icon: Icons.quiz_outlined,
        iconBg: isDark
            ? AppColors.danger.withValues(alpha: 0.22)
            : const Color(0xFFFDE8E8),
        iconColor: isDark ? const Color(0xFFFCA5A5) : AppColors.dangerDark,
        categoryColor: context.textSecondary,
      );
    }
    return (
      icon: Icons.access_time_rounded,
      iconBg: isDark
          ? AppColors.primaryLight.withValues(alpha: 0.22)
          : AppColors.primarySoft,
      iconColor: isDark ? AppColors.primaryLight : AppColors.primaryDark,
      categoryColor: context.primaryColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final items = storage.reminders;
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
              'Notifications',
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            centerTitle: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: TextButton(
                  onPressed: storage.markAllRemindersRead,
                  child: Text(
                    'Mark All Read',
                    style: TextStyle(
                      color: context.primaryColor,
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
              child: items.isEmpty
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
                            Icons.notifications_none_rounded,
                            size: 36,
                            color: context.textSecondary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No reminders yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap + to schedule a local study or exam reminder.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: List.generate(items.length, (i) {
                        final item = items[i];
                        final style = _styleForReminder(item, isDark, context);
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: i < items.length - 1 ? 14 : 0,
                          ),
                          child: _buildNotificationCard(
                            context: context,
                            item: item,
                            icon: style.icon,
                            iconBgColor: style.iconBg,
                            iconColor: style.iconColor,
                            categoryColor: style.categoryColor,
                          ),
                        );
                      }),
                    ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddReminderScreen()),
            ),
            backgroundColor: AppColors.primary,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 26),
          ),
        );
      },
    );
  }

  Widget _buildNotificationCard({
    required BuildContext context,
    required ReminderItem item,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required Color categoryColor,
  }) {
    final isDark = context.isDark;
    final isUnread = !item.isRead;
    return GestureDetector(
      onTap: () => LocalStorageService.instance.markReminderRead(item.id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isUnread
                ? (isDark
                      ? AppColors.primaryLight.withValues(alpha: 0.4)
                      : const Color(0xFFDAD7FF))
                : context.borderColor,
          ),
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
                        item.category,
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
                          decoration: BoxDecoration(
                            color: context.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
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
                    item.notes,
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
    );
  }
}
