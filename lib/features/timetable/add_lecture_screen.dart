import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/date_time_picker_field.dart';
import '../../core/widgets/subject_picker_field.dart';
import '../../models/lecture.dart';
import '../../services/local_storage_service.dart';

class AddLectureScreen extends StatefulWidget {
  final Lecture? existingLecture;

  const AddLectureScreen({super.key, this.existingLecture});

  @override
  State<AddLectureScreen> createState() => _AddLectureScreenState();
}

class _AddLectureScreenState extends State<AddLectureScreen> {
  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  late String _selectedDay;

  late final TextEditingController _subjectController;
  late final TextEditingController _titleController;
  late final TextEditingController _startTimeController;
  late final TextEditingController _endTimeController;
  late final TextEditingController _locationController;
  late final TextEditingController _lecturerController;
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingLecture;
    if (existing != null) {
      _selectedDay =
          _days.contains(existing.dayOfWeek) ? existing.dayOfWeek : 'Friday';
      _subjectController = TextEditingController(text: existing.code);
      _titleController = TextEditingController(text: existing.title);
      _startTimeController = TextEditingController(text: existing.startTime);
      _endTimeController = TextEditingController(text: existing.endTime);
      _locationController = TextEditingController(text: existing.location);
      _lecturerController = TextEditingController(text: existing.lecturer);
      _descriptionController = TextEditingController(text: existing.description);
    } else {
      _selectedDay = 'Friday';
      _subjectController = TextEditingController();
      _titleController = TextEditingController();
      _startTimeController = TextEditingController(text: '10:00 AM');
      _endTimeController = TextEditingController(text: '11:30 AM');
      _locationController = TextEditingController();
      _lecturerController = TextEditingController();
      _descriptionController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _titleController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _locationController.dispose();
    _lecturerController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveLecture() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a lecture title')),
      );
      return;
    }

    final rawCode = _subjectController.text.split('—').first.trim();
    final code = rawCode.isEmpty ? 'Course' : rawCode;
    final location = _locationController.text.trim().isEmpty
        ? 'Main Hall'
        : _locationController.text.trim();
    final lecturer = _lecturerController.text.trim().isEmpty
        ? 'Course Instructor'
        : _lecturerController.text.trim();

    final storage = LocalStorageService.instance;
    final existing = widget.existingLecture;
    if (existing != null) {
      await storage.updateLecture(
        existing.copyWith(
          code: code,
          title: title,
          dayOfWeek: _selectedDay,
          startTime: _startTimeController.text.trim(),
          endTime: _endTimeController.text.trim(),
          location: location,
          lecturer: lecturer,
          description: _descriptionController.text.trim(),
        ),
      );
    } else {
      await storage.addLecture(
        Lecture(
          id: storage.nextId('lec'),
          code: code,
          title: title,
          dayOfWeek: _selectedDay,
          startTime: _startTimeController.text.trim(),
          endTime: _endTimeController.text.trim(),
          location: location,
          lecturer: lecturer,
          description: _descriptionController.text.trim(),
        ),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lecture saved locally')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingLecture != null;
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
          isEditing ? 'Edit Lecture' : 'Add Lecture',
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
                    _buildLabel(context, 'Subject Name'),
                    const SizedBox(height: 8),
                    SubjectPickerField(
                      controller: _subjectController,
                      hintText: 'e.g., ME 201 — Thermodynamics',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Lecture Title'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _titleController,
                      hintText: 'e.g., Balanced Search Trees',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Day of Week'),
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
                          value: _selectedDay,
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
                          items: _days
                              .map(
                                (d) => DropdownMenuItem(
                                  value: d,
                                  child: Text(d),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedDay = value);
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
                              _buildLabel(context, 'Start Time'),
                              const SizedBox(height: 8),
                              PickerFormField(
                                controller: _startTimeController,
                                icon: Icons.access_time_rounded,
                                onTap: () => pickAlarmTimeIntoController(
                                  context: context,
                                  controller: _startTimeController,
                                  title: 'Select Start Time',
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
                              _buildLabel(context, 'End Time'),
                              const SizedBox(height: 8),
                              PickerFormField(
                                controller: _endTimeController,
                                icon: Icons.access_time_rounded,
                                onTap: () => pickAlarmTimeIntoController(
                                  context: context,
                                  controller: _endTimeController,
                                  title: 'Select End Time',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Location'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _locationController,
                      hintText: 'e.g., Engineering Hall, Room 304',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Lecturer Name'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _lecturerController,
                      hintText: 'e.g., Dr. Alan Silva',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Description (Optional)'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 3,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: context.textPrimary,
                        height: 1.45,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Room notes or syllabus topics...',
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
                  onPressed: _saveLecture,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save Lecture',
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
}
