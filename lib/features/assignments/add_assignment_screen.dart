import 'package:material_ui/material_ui.dart';

class AddAssignmentScreen extends StatefulWidget {
  const AddAssignmentScreen({super.key});

  @override
  State<AddAssignmentScreen> createState() => _AddAssignmentScreenState();
}

class _AddAssignmentScreenState extends State<AddAssignmentScreen> {
  static const Color _bgLight = Color(0xFFF8FAFC);
  static const Color _borderLight = Color(0xFFE2E8F0);
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _primaryIndigo = Color(0xFF4F46E5);

  static const _subjects = [
    'CS 301 — Operating Systems',
    'CS 202 — Data Structures',
    'MATH 204 — Linear Algebra',
    'CS 240 — Database Systems',
  ];

  String _selectedSubject = _subjects[0];
  String _selectedPriority = 'High';

  late final TextEditingController _titleController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _dateController = TextEditingController(text: '12/21/2026');
    _timeController = TextEditingController(text: '11:59 PM');
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveAssignment() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Assignment saved locally')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgLight,
      appBar: AppBar(
        backgroundColor: _bgLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: _borderLight),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: _textPrimary,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Add Assignment',
          style: TextStyle(
            color: _textPrimary,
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
                    _buildLabel('Assignment Title'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      _titleController,
                      hintText: 'e.g., Operating Systems Lab 4',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Subject'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _borderLight),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedSubject,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: _textSecondary,
                          ),
                          style: const TextStyle(
                            fontSize: 15,
                            color: _textPrimary,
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
                              _buildLabel('Due Date'),
                              const SizedBox(height: 8),
                              _buildTextField(_dateController),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Due Time'),
                              const SizedBox(height: 8),
                              _buildTextField(_timeController),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Priority'),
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
                    _buildLabel('Notes & Requirements'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: _textPrimary,
                        height: 1.45,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Add submission instructions or checklist items...',
                        hintStyle: const TextStyle(
                          color: _textSecondary,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.all(16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: _borderLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: _borderLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                            color: _primaryIndigo,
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
                    backgroundColor: _primaryIndigo,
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

  static Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.bold,
        color: _textPrimary,
      ),
    );
  }

  static Widget _buildTextField(
    TextEditingController controller, {
    String? hintText,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        fontSize: 15,
        color: _textPrimary,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: _textSecondary, fontSize: 14.5),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: _borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: _borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: _primaryIndigo, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildPriorityButton(String label) {
    final isSelected = _selectedPriority == label;
    final Color bgColor;
    final Color borderColor;
    final Color textColor;

    if (isSelected && label == 'High') {
      bgColor = const Color(0xFFFDF0D5);
      borderColor = const Color(0xFFF59E0B);
      textColor = const Color(0xFF78350F);
    } else if (isSelected) {
      bgColor = const Color(0xFFE0DCFF);
      borderColor = _primaryIndigo;
      textColor = const Color(0xFF1E1B4B);
    } else {
      bgColor = Colors.white;
      borderColor = _borderLight;
      textColor = _textPrimary;
    }

    return GestureDetector(
      onTap: () => setState(() => _selectedPriority = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.4 : 1,
          ),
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
