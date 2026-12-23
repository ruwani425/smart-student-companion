import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/date_time_picker_field.dart';
import '../../models/assignment.dart';
import '../../services/local_storage_service.dart';

class AddAssignmentScreen extends StatefulWidget {
  final Assignment? existingAssignment;

  const AddAssignmentScreen({super.key, this.existingAssignment});

  @override
  State<AddAssignmentScreen> createState() => _AddAssignmentScreenState();
}

class _AddAssignmentScreenState extends State<AddAssignmentScreen> {
  static const _subjects = [
    'CS 301 — Operating Systems',
    'CS 202 — Data Structures',
    'MATH 204 — Linear Algebra',
    'CS 240 — Database Systems',
  ];

  late String _selectedSubject;
  late String _selectedPriority;

  late final TextEditingController _titleController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAssignment;
    if (existing != null) {
      _selectedSubject = _subjects.firstWhere(
        (s) => s.startsWith(existing.courseCode),
        orElse: () => _subjects[0],
      );
      _selectedPriority = existing.priority;
      final parts = existing.dueDate.split(',');
      _titleController = TextEditingController(text: existing.title);
      _dateController = TextEditingController(
        text: parts.isNotEmpty ? parts[0].trim() : '12/21/2026',
      );
      _timeController = TextEditingController(
        text: parts.length > 1 ? parts[1].trim() : '11:59 PM',
      );
      _notesController = TextEditingController(text: existing.notes);
    } else {
      _selectedSubject = _subjects[0];
      _selectedPriority = 'High';
      _titleController = TextEditingController();
      _dateController = TextEditingController(
        text: DateTimePickerHelper.formatDate(
          DateTime.now(),
          PickerDateFormat.slashNumeric,
        ),
      );
      _timeController = TextEditingController(text: '11:59 PM');
      _notesController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveAssignment() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an assignment title')),
      );
      return;
    }

    final courseCode = _selectedSubject.split('—').first.trim();
    final dueDate =
        '${_dateController.text.trim()}, ${_timeController.text.trim()}';
    final storage = LocalStorageService.instance;
    final existing = widget.existingAssignment;

    if (existing != null) {
      await storage.updateAssignment(
        existing.copyWith(
          title: title,
          courseCode: courseCode,
          dueDate: dueDate,
          priority: _selectedPriority,
          notes: _notesController.text.trim(),
        ),
      );
    } else {
      await storage.addAssignment(
        Assignment(
          id: storage.nextId('asg'),
          title: title,
          courseCode: courseCode,
          dueDate: dueDate,
          priority: _selectedPriority,
          status: 'Pending',
          notes: _notesController.text.trim(),
        ),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Assignment saved locally')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingAssignment != null;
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
          isEditing ? 'Edit Assignment' : 'Add Assignment',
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
                    _buildLabel(context, 'Assignment Title'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _titleController,
                      hintText: 'e.g., Operating Systems Lab 4',
                    ),
                    const SizedBox(height: 16),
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
                          dropdownColor: context.surfaceColor,
                          isExpanded: true,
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
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Due Date'),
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
                              _buildLabel(context, 'Due Time'),
                              const SizedBox(height: 8),
                              PickerFormField(
                                controller: _timeController,
                                icon: Icons.access_time_rounded,
                                onTap: () => pickAlarmTimeIntoController(
                                  context: context,
                                  controller: _timeController,
                                  title: 'Select Due Time',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Priority'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildPriorityButton('Low')),
                        const SizedBox(width: 10),
                        Expanded(child: _buildPriorityButton('Medium')),
                        const SizedBox(width: 10),
                        Expanded(child: _buildPriorityButton('High')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Notes & Requirements'),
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
                        hintText:
                            'Add submission instructions or checklist items...',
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
                  onPressed: _saveAssignment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save Assignment',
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

  Widget _buildPriorityButton(String label) {
    final isDark = context.isDark;
    final isSelected = _selectedPriority == label;
    final bgColor = isSelected
        ? (isDark
              ? AppColors.warning.withValues(alpha: 0.25)
              : AppColors.warningSoft)
        : context.surfaceColor;
    final borderColor = isSelected ? AppColors.warning : context.borderColor;
    final textColor = isSelected
        ? (isDark ? const Color(0xFFFCD34D) : AppColors.warningDark)
        : context.textPrimary;

    return GestureDetector(
      onTap: () => setState(() => _selectedPriority = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: isSelected ? 1.4 : 1),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
