import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/date_time_picker_field.dart';
import '../../services/notification_service.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  static const _courses = [
    'CS 202 — Data Structures & Algorithms',
    'MATH 204 — Linear Algebra',
    'CS 301 — Operating Systems',
    'General / Personal',
  ];
  static const _repeatOptions = ['Once', 'Daily', 'Weekly', 'Custom'];

  String _selectedCourse = _courses[0];
  String _selectedRepeat = 'Once';
  bool _priorityAlarm = true;
  bool _earlyPreAlert = false;

  late final TextEditingController _titleController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _dateController = TextEditingController(
      text: DateTimePickerHelper.formatDate(
        DateTime.now(),
        PickerDateFormat.slashNumeric,
      ),
    );
    _timeController = TextEditingController(text: '08:30 AM');
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveReminder() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a reminder title')),
      );
      return;
    }

    final courseCode = _selectedCourse.split('—').first.trim();
    await NotificationService.instance.scheduleReminder(
      title: title,
      courseCode: courseCode,
      date: _dateController.text.trim(),
      time: _timeController.text.trim(),
      repeatOption: _selectedRepeat,
      priorityAlarm: _priorityAlarm,
      earlyPreAlert: _earlyPreAlert,
      notes: _noteController.text.trim(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder saved locally')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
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
              icon: Icons.close_rounded,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          'Add Reminder',
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 19.5,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.accentTealLight.withValues(alpha: 0.16)
                      : const Color(0xFFA7F3D0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      size: 14,
                      color: isDark
                          ? AppColors.accentTealLight
                          : AppColors.accentTealDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Local Alert',
                      style: TextStyle(
                        color: isDark
                            ? AppColors.accentTealLight
                            : AppColors.accentTealDark,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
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
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel(context, 'Reminder Title'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _titleController,
                      hintText: 'e.g., Review Lecture Notes',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Course or Category'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedCourse,
                          dropdownColor: context.surfaceColor,
                          isExpanded: true,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: context.textSecondary,
                          ),
                          style: TextStyle(
                            fontSize: 14.5,
                            color: context.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          items: _courses
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(
                                    c,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedCourse = v);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Date'),
                              const SizedBox(height: 8),
                              PickerFormField(
                                controller: _dateController,
                                icon: Icons.calendar_today_rounded,
                                onTap: () => pickDateIntoController(
                                  context: context,
                                  controller: _dateController,
                                  format: PickerDateFormat.slashNumeric,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Time'),
                              const SizedBox(height: 8),
                              PickerFormField(
                                controller: _timeController,
                                icon: Icons.access_time_rounded,
                                onTap: () => pickAlarmTimeIntoController(
                                  context: context,
                                  controller: _timeController,
                                  title: 'Select Reminder Time',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Repeat'),
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(_repeatOptions.length, (i) {
                        final option = _repeatOptions[i];
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: i < _repeatOptions.length - 1 ? 8 : 0,
                            ),
                            child: _buildRepeatButton(option),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Container(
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
                        children: [
                          _buildToggleRow(
                            iconBg: isDark
                                ? const Color(0xFF2B2342)
                                : AppColors.accentPurpleSoft,
                            iconColor: isDark
                                ? const Color(0xFFD8B4FE)
                                : const Color(0xFF3B0764),
                            icon: Icons.alarm_rounded,
                            title: 'Priority Alarm',
                            subtitle: 'Ring with sound & vibration',
                            value: _priorityAlarm,
                            onChanged: (v) =>
                                setState(() => _priorityAlarm = v),
                          ),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: context.dividerColor,
                            indent: 16,
                            endIndent: 16,
                          ),
                          _buildToggleRow(
                            iconBg: context.dividerColor,
                            iconColor: context.textPrimary,
                            icon: Icons.snooze_rounded,
                            title: 'Early Pre-Alert',
                            subtitle: 'Notify 15 minutes before',
                            value: _earlyPreAlert,
                            onChanged: (v) =>
                                setState(() => _earlyPreAlert = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Note (Optional)'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _noteController,
                      maxLines: 3,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: context.textPrimary,
                        height: 1.45,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Add details or topics to review...',
                        hintStyle: TextStyle(
                          color: context.textSecondary,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: context.surfaceColor,
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: context.borderColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: context.borderColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(
                            color: context.primaryColor,
                            width: 1.5,
                          ),
                        ),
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
                  onPressed: _saveReminder,
                  icon: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                  label: const Text(
                    'Save Reminder',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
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
  }

  Widget _buildToggleRow({
    required Color iconBg,
    required Color iconColor,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: context.primaryColor,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: context.borderColor,
          ),
        ],
      ),
    );
  }

  static Widget _buildLabel(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.bold,
        color: context.textPrimary,
      ),
    );
  }

  static Widget _buildTextField(
    BuildContext context,
    TextEditingController controller, {
    String? hintText,
  }) {
    return TextField(
      controller: controller,
      style: TextStyle(
        fontSize: 14.5,
        color: context.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: context.textSecondary, fontSize: 14),
        filled: true,
        fillColor: context.surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: context.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: context.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: context.primaryColor, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildRepeatButton(String label) {
    final isDark = context.isDark;
    final isSelected = _selectedRepeat == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedRepeat = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primaryLight : AppColors.primarySoft)
              : context.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.primaryLight : const Color(0xFF818CF8))
                : context.borderColor,
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? (isDark ? AppColors.darkBackground : AppColors.primaryDark)
                  : context.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
