import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/date_time_picker_field.dart';
import '../../models/study_session.dart';
import '../../services/local_storage_service.dart';

class AddStudySessionScreen extends StatefulWidget {
  const AddStudySessionScreen({super.key});

  @override
  State<AddStudySessionScreen> createState() => _AddStudySessionScreenState();
}

class _AddStudySessionScreenState extends State<AddStudySessionScreen> {
  static const _subjects = [
    'MATH 204 — Linear Algebra',
    'CS 202 — Data Structures',
    'CS 301 — Operating Systems',
  ];

  String _selectedSubject = _subjects[0];
  String _selectedDuration = '45 min';

  late final TextEditingController _topicController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _topicController = TextEditingController();
    _dateController = TextEditingController(
      text: DateTimePickerHelper.formatDate(
        DateTime.now(),
        PickerDateFormat.slashNumeric,
      ),
    );
    _timeController = TextEditingController(text: '04:00 PM');
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _topicController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _scheduleSession() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a session topic')),
      );
      return;
    }

    final courseCode = _selectedSubject.split('—').first.trim();
    final mins = int.tryParse(_selectedDuration.split(' ').first) ?? 45;
    final storage = LocalStorageService.instance;

    await storage.addStudySession(
      StudySession(
        id: storage.nextId('ses'),
        courseCode: courseCode,
        topic: topic,
        date: _dateController.text.trim(),
        startTime: _timeController.text.trim(),
        targetMinutes: mins,
        notes: _notesController.text.trim(),
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Study session scheduled locally')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
          'Add Study Session',
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 19.5,
          ),
        ),
        centerTitle: false,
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
                    _buildLabel(context, 'Subject'),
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
                          value: _selectedSubject,
                          isExpanded: true,
                          dropdownColor: context.surfaceColor,
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: context.textSecondary,
                          ),
                          style: TextStyle(
                            fontSize: 15,
                            color: context.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          items: _subjects
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedSubject = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Session Topic'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _topicController,
                      hintText: 'e.g., Eigenvalues & Problem Set 4',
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
                              _buildLabel(context, 'Start Time'),
                              const SizedBox(height: 8),
                              PickerFormField(
                                controller: _timeController,
                                icon: Icons.access_time_rounded,
                                onTap: () => pickAlarmTimeIntoController(
                                  context: context,
                                  controller: _timeController,
                                  title: 'Select Study Start Time',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Target Duration'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildDurationButton('25 min')),
                        const SizedBox(width: 10),
                        Expanded(child: _buildDurationButton('45 min')),
                        const SizedBox(width: 10),
                        Expanded(child: _buildDurationButton('60 min')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Study Goal Notes'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: context.textPrimary,
                        height: 1.45,
                      ),
                      decoration: InputDecoration(
                        hintText: 'What do you want to finish in this session?',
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
                child: ElevatedButton(
                  onPressed: _scheduleSession,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Schedule Session',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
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
        fontSize: 15,
        color: context.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: context.textSecondary, fontSize: 14.5),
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

  Widget _buildDurationButton(String label) {
    final isDark = context.isDark;
    final isSelected = _selectedDuration == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedDuration = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                    ? AppColors.primaryLight.withValues(alpha: 0.22)
                    : AppColors.primarySoft)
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
                  ? (isDark ? AppColors.primaryLight : AppColors.primaryDark)
                  : context.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
