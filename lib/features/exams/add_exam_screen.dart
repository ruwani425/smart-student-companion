import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/date_time_picker_field.dart';
import '../../core/widgets/subject_picker_field.dart';
import '../../models/exam.dart';
import '../../services/local_storage_service.dart';

class AddExamScreen extends StatefulWidget {
  final Exam? existingExam;

  const AddExamScreen({super.key, this.existingExam});

  @override
  State<AddExamScreen> createState() => _AddExamScreenState();
}

class _AddExamScreenState extends State<AddExamScreen> {
  static const _examTypes = ['Written Final', 'Midterm', 'Practical Lab', 'Quiz'];
  static const _prepStatuses = [
    'Not Started (0%)',
    'In Progress (50%)',
    'Nearly Ready (75%)',
    'Fully Prepared (100%)',
  ];

  late String _selectedExamType;
  late String _selectedPrepStatus;

  late final TextEditingController _subjectController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _durationController;
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingExam;
    if (existing != null) {
      _subjectController = TextEditingController(
        text: existing.title.trim().isEmpty
            ? existing.courseCode
            : '${existing.courseCode} — ${existing.title}',
      );
      _selectedExamType = _examTypes.contains(existing.examType)
          ? existing.examType
          : _examTypes[0];
      if (existing.preparationProgress >= 0.95) {
        _selectedPrepStatus = _prepStatuses[3];
      } else if (existing.preparationProgress >= 0.7) {
        _selectedPrepStatus = _prepStatuses[2];
      } else if (existing.preparationProgress >= 0.4) {
        _selectedPrepStatus = _prepStatuses[1];
      } else {
        _selectedPrepStatus = _prepStatuses[0];
      }
      _dateController = TextEditingController(text: existing.date);
      _timeController = TextEditingController(text: existing.startTime);
      _durationController = TextEditingController(
        text: existing.durationMinutes.toString(),
      );
      _locationController = TextEditingController(text: existing.location);
    } else {
      _subjectController = TextEditingController();
      _selectedExamType = _examTypes[0];
      _selectedPrepStatus = _prepStatuses[2];
      _dateController = TextEditingController(
        text: DateTimePickerHelper.formatDate(
          DateTime.now(),
          PickerDateFormat.shortMonth,
        ),
      );
      _timeController = TextEditingController(text: '09:00 AM');
      _durationController = TextEditingController(text: '150');
      _locationController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _durationController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  double _prepValue() {
    if (_selectedPrepStatus.contains('100%')) return 1.0;
    if (_selectedPrepStatus.contains('75%')) return 0.75;
    if (_selectedPrepStatus.contains('50%')) return 0.50;
    return 0.0;
  }

  Future<void> _saveExam() async {
    final rawSubject = _subjectController.text.trim();
    if (rawSubject.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the subject or exam name')),
      );
      return;
    }
    final parts = rawSubject.split('—');
    final courseCode = parts.first.trim();
    final title = parts.length > 1 && parts[1].trim().isNotEmpty
        ? parts[1].trim()
        : courseCode;
    final duration = int.tryParse(_durationController.text.trim()) ?? 120;
    final location = _locationController.text.trim().isEmpty
        ? 'Exam Hall'
        : _locationController.text.trim();

    final storage = LocalStorageService.instance;
    final existing = widget.existingExam;
    if (existing != null) {
      await storage.updateExam(
        existing.copyWith(
          courseCode: courseCode,
          examType: _selectedExamType,
          title: title,
          date: _dateController.text.trim(),
          startTime: _timeController.text.trim(),
          durationMinutes: duration,
          location: location,
          preparationProgress: _prepValue(),
        ),
      );
    } else {
      await storage.addExam(
        Exam(
          id: storage.nextId('exm'),
          courseCode: courseCode,
          examType: _selectedExamType,
          title: title,
          date: _dateController.text.trim(),
          startTime: _timeController.text.trim(),
          durationMinutes: duration,
          location: location,
          preparationProgress: _prepValue(),
        ),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Examination saved locally')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingExam != null;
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
          isEditing ? 'Edit Examination' : 'Add Examination',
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
                    SubjectPickerField(
                      controller: _subjectController,
                      hintText: 'e.g., ME 201 — Thermodynamics',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Exam Type'),
                    const SizedBox(height: 8),
                    _buildDropdown(
                      context: context,
                      value: _selectedExamType,
                      items: _examTypes,
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedExamType = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Exam Date'),
                              const SizedBox(height: 8),
                              PickerFormField(
                                controller: _dateController,
                                icon: Icons.calendar_today_rounded,
                                onTap: () => pickDateIntoController(
                                  context: context,
                                  controller: _dateController,
                                  format: PickerDateFormat.shortMonth,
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
                                  title: 'Select Exam Start Time',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Duration (mins)'),
                              const SizedBox(height: 8),
                              _buildTextField(
                                context,
                                _durationController,
                                keyboardType: TextInputType.number,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Location'),
                              const SizedBox(height: 8),
                              _buildTextField(
                                context,
                                _locationController,
                                hintText: 'e.g., Hall B / Room 204',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Preparation Status'),
                    const SizedBox(height: 8),
                    _buildDropdown(
                      context: context,
                      value: _selectedPrepStatus,
                      items: _prepStatuses,
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedPrepStatus = v);
                      },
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
                  onPressed: _saveExam,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save Exam',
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

  Widget _buildDropdown({
    required BuildContext context,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.borderColor),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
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
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  static Widget _buildTextField(
    BuildContext context,
    TextEditingController controller, {
    String? hintText,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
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
