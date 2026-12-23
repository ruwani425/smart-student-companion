import 'package:material_ui/material_ui.dart';

import '../../services/local_storage_service.dart';
import '../theme/app_colors.dart';

/// Editable course/subject input with 1-tap suggestions built dynamically
/// from the student's own saved lectures, assignments, exams, and notes.
class SubjectPickerField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool includeGeneralOption;

  const SubjectPickerField({
    super.key,
    required this.controller,
    this.hintText = 'e.g., ENG 101 — Engineering Design',
    this.includeGeneralOption = false,
  });

  /// Collects unique saved course labels from local storage without hardcoded CS/MATH bias.
  static List<String> savedSubjects({bool includeGeneral = false}) {
    final storage = LocalStorageService.instance;
    final seenCodes = <String>{};
    final items = <String>[];

    void addCandidate(String raw) {
      final clean = raw.trim();
      if (clean.isEmpty) return;
      final codeKey = clean.split('—').first.trim().toLowerCase();
      if (codeKey.isEmpty || codeKey == 'general' || seenCodes.contains(codeKey)) {
        return;
      }
      seenCodes.add(codeKey);
      items.add(clean);
    }

    for (final l in storage.lectures) {
      addCandidate(l.title.trim().isEmpty ? l.code : '${l.code} — ${l.title}');
    }
    for (final e in storage.exams) {
      addCandidate(e.title.trim().isEmpty ? e.courseCode : '${e.courseCode} — ${e.title}');
    }
    for (final a in storage.assignments) {
      addCandidate(a.courseCode);
    }
    for (final n in storage.notes) {
      addCandidate(n.courseCode);
    }
    for (final s in storage.studySessions) {
      addCandidate(s.courseCode);
    }

    if (includeGeneral) {
      items.add('General / Personal');
    }
    return items;
  }

  Future<void> _showSavedPicker(
    BuildContext context,
    List<String> options,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Saved Courses',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: context.dividerColor),
                  itemBuilder: (_, i) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.menu_book_outlined,
                      size: 20,
                      color: context.primaryColor,
                    ),
                    title: Text(
                      options[i],
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    onTap: () => Navigator.pop(sheetCtx, options[i]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (picked != null) {
      controller.text = picked;
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = savedSubjects(includeGeneral: includeGeneralOption);
    final isDark = context.isDark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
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
              horizontal: 16,
              vertical: 15,
            ),
            suffixIcon: options.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Choose saved course',
                    onPressed: () => _showSavedPicker(context, options),
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: context.textSecondary,
                    ),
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
        ),
        if (options.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: options.length.clamp(0, 6),
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = options[index];
                final shortLabel = item.split('—').first.trim();
                return ActionChip(
                  label: Text(
                    shortLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.primaryColor,
                    ),
                  ),
                  backgroundColor: isDark
                      ? AppColors.primaryLight.withValues(alpha: 0.14)
                      : AppColors.primarySurface,
                  side: BorderSide(
                    color: isDark
                        ? AppColors.primaryLight.withValues(alpha: 0.3)
                        : const Color(0xFFDAD7FF),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onPressed: () => controller.text = item,
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
