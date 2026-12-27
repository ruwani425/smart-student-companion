import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../core/widgets/profile_avatar.dart';
import '../../services/local_storage_service.dart';
import '../../services/profile_image_service.dart';
import '../dashboard/dashboard_screen.dart';

class EditProfileScreen extends StatefulWidget {
  final bool isOnboardingSetup;

  const EditProfileScreen({super.key, this.isOnboardingSetup = false});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color _accentIndigo = Color(0xFF5B46F6);
  static const List<String> _academicYears = [
    'Year 1',
    'Year 2',
    'Year 3',
    'Year 4',
    'Graduate',
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _universityController;
  late final TextEditingController _majorController;
  late final TextEditingController _studentIdController;
  late final TextEditingController _studyGoalController;
  late String _selectedYear;

  @override
  void initState() {
    super.initState();
    final p = LocalStorageService.instance.profile;
    _nameController = TextEditingController(text: p.name);
    _universityController = TextEditingController(text: p.institution);
    _majorController = TextEditingController(text: p.major);
    _studentIdController = TextEditingController(text: p.studentId);
    _studyGoalController = TextEditingController(
      text: p.dailyStudyGoalHours.toString(),
    );
    _selectedYear = _academicYears.contains(p.academicYear)
        ? p.academicYear
        : 'Year 1';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _universityController.dispose();
    _majorController.dispose();
    _studentIdController.dispose();
    _studyGoalController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final updated = await ProfileImageService.instance
          .pickAndSaveProfilePhoto(source: source);
      if (!mounted) return;
      if (updated != null) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo saved locally on device'),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open device image picker'),
        ),
      );
    }
  }

  void _showPhotoSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.photo_library_outlined,
                color: context.primaryColor,
              ),
              title: Text(
                'Choose from Device Gallery',
                style: TextStyle(color: context.textPrimary),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: Icon(
                  Icons.camera_alt_outlined,
                  color: context.primaryColor,
                ),
                title: Text(
                  'Take Photo with Camera',
                  style: TextStyle(color: context.textPrimary),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(ImageSource.camera);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _finishOnboardingToDashboard() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  Future<void> _saveChanges() async {
    final storage = LocalStorageService.instance;
    final goal = int.tryParse(_studyGoalController.text.trim()) ?? 4;
    await storage.updateProfile(
      storage.profile.copyWith(
        name: _nameController.text.trim().isEmpty
            ? 'Student'
            : _nameController.text.trim(),
        institution: _universityController.text.trim(),
        major: _majorController.text.trim(),
        studentId: _studentIdController.text.trim(),
        academicYear: _selectedYear,
        dailyStudyGoalHours: goal,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved locally on device')),
    );
    if (widget.isOnboardingSetup) {
      _finishOnboardingToDashboard();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Scaffold(
      backgroundColor: isDark ? context.bgColor : const Color(0xFFF8F9FD),
      appBar: AppBar(
        backgroundColor: isDark ? context.bgColor : const Color(0xFFF8F9FD),
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: !widget.isOnboardingSetup,
        leadingWidth: widget.isOnboardingSetup ? 0 : 64,
        leading: widget.isOnboardingSetup
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Center(
                  child: CircularIconButton(
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
        title: Text(
          widget.isOnboardingSetup ? 'Complete Your Profile' : 'Edit Profile',
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        actions: widget.isOnboardingSetup
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton(
                    onPressed: _finishOnboardingToDashboard,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: context.primaryColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ]
            : null,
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
                    if (!widget.isOnboardingSetup) ...[
                      Center(
                        child: Stack(
                          children: [
                            GestureDetector(
                              onTap: _showPhotoSourceSheet,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isDark
                                        ? AppColors.primaryLight
                                        : const Color(0xFFA5B4FC),
                                    width: 2,
                                  ),
                                ),
                                child: ProfileAvatar(
                                  profile: LocalStorageService.instance.profile,
                                  size: 92,
                                  fallbackBgColor: isDark
                                      ? AppColors.primaryLight.withValues(
                                          alpha: 0.22,
                                        )
                                      : const Color(0xFFEFEBFF),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _showPhotoSourceSheet,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _accentIndigo,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: context.surfaceColor,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: GestureDetector(
                          onTap: () => _pickPhoto(ImageSource.gallery),
                          child: Text(
                            'Choose from device gallery',
                            style: TextStyle(
                              color: isDark
                                  ? AppColors.primaryLight
                                  : _accentIndigo,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    _buildLabel(context, 'Full Name'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _nameController,
                      hintText: 'Enter your full name',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'University / Institution'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _universityController,
                      hintText: 'e.g., University of Colombo',
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Degree & Major'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _majorController,
                      hintText: 'e.g., Engineering, Medicine, Business',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel(context, 'Academic Year'),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: context.surfaceColor,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: context.borderColor,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _selectedYear,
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
                                    items: _academicYears
                                        .map(
                                          (year) => DropdownMenuItem(
                                            value: year,
                                            child: Text(year),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() {
                                          _selectedYear = value;
                                        });
                                      }
                                    },
                                  ),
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
                              _buildLabel(context, 'Student ID (Optional)'),
                              const SizedBox(height: 8),
                              _buildTextField(
                                context,
                                _studentIdController,
                                hintText: 'e.g., STU-2026-001',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildLabel(context, 'Daily Study Goal (Hours)'),
                    const SizedBox(height: 8),
                    _buildTextField(
                      context,
                      _studyGoalController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.primaryLight.withValues(alpha: 0.16)
                            : const Color(0xFFF1EEFF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.primaryLight.withValues(alpha: 0.32)
                              : const Color(0xFFD8D0FF),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.smartphone_rounded,
                            color: isDark
                                ? AppColors.primaryLight
                                : AppColors.primaryDark,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Your profile details are stored locally on this device only and never uploaded to external servers.',
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? context.textPrimary
                                    : AppColors.primaryDark,
                                height: 1.4,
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: widget.isOnboardingSetup
                            ? _finishOnboardingToDashboard
                            : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: context.surfaceColor,
                          side: BorderSide(color: context.borderColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          widget.isOnboardingSetup ? 'Skip' : 'Cancel',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _saveChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accentIndigo,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.isOnboardingSetup
                                ? 'Save & Continue'
                                : 'Save Changes',
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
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
    TextInputType? keyboardType,
    String? hintText,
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
        hintStyle: TextStyle(color: context.textSecondary, fontSize: 14),
        filled: true,
        fillColor: context.surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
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
          borderSide: BorderSide(
            color: context.isDark ? AppColors.primaryLight : _accentIndigo,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
