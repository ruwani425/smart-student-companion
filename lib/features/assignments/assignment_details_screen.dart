import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/assignment.dart';
import '../../services/local_storage_service.dart';
import 'add_assignment_screen.dart';

class AssignmentDetailsScreen extends StatefulWidget {
  final String? assignmentId;
  final String courseCode;
  final String title;
  final String description;
  final String dueDateText;
  final String priority;
  final int subtaskCount;

  const AssignmentDetailsScreen({
    super.key,
    this.assignmentId,
    this.courseCode = 'CS 301 • Operating Systems',
    this.title = 'Operating Systems Lab 3: Process Scheduling',
    this.description =
        'Implement a multi-level feedback queue scheduler in C and compare turnaround times against Round Robin using the provided trace files.',
    this.dueDateText = 'Dec 19, 11:59 PM',
    this.priority = 'High Priority',
    this.subtaskCount = 3,
  });

  @override
  State<AssignmentDetailsScreen> createState() =>
      _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState extends State<AssignmentDetailsScreen> {
  bool _fallbackCompleted = false;

  Assignment? _resolveStoredAssignment(LocalStorageService storage) {
    final id = widget.assignmentId;
    if (id == null) return null;
    for (final a in storage.assignments) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<void> _confirmDelete(Assignment? stored) async {
    final title = stored?.title ?? widget.title;
    final confirmed = await showDeleteAssignmentDialog(
      context,
      assignmentTitle: title,
      subtaskCount: widget.subtaskCount,
    );
    if (confirmed == true && mounted) {
      if (stored != null) {
        await LocalStorageService.instance.deleteAssignment(stored.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "$title"')),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final stored = _resolveStoredAssignment(storage);
        final courseCode = stored?.courseCode ?? widget.courseCode;
        final title = stored?.title ?? widget.title;
        final description = (stored != null && stored.notes.isNotEmpty)
            ? stored.notes
            : widget.description;
        final dueDateText = stored?.dueDate ?? widget.dueDateText;
        final priority =
            stored != null ? '${stored.priority} Priority' : widget.priority;
        final isCompleted = stored?.isCompleted ?? _fallbackCompleted;
        final statusLabel = isCompleted
            ? 'Completed'
            : (stored?.status ?? 'In Progress');

        final isDark = context.isDark;
        final cardShadow = isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ];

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
              'Assignment Details',
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 18.5,
              ),
            ),
            centerTitle: false,
            actions: [
              Center(
                child: CircularIconButton(
                  icon: Icons.edit_outlined,
                  iconSize: 19,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AddAssignmentScreen(existingAssignment: stored),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: CircularIconButton(
                    icon: Icons.delete_outline_rounded,
                    backgroundColor: isDark
                        ? AppColors.dangerDark.withValues(alpha: 0.25)
                        : AppColors.dangerSoft,
                    borderColor: isDark
                        ? AppColors.dangerDark
                        : AppColors.dangerSoft,
                    iconColor: isDark
                        ? const Color(0xFFFCA5A5)
                        : AppColors.dangerDark,
                    onPressed: () => _confirmDelete(stored),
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
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: context.borderColor),
                            boxShadow: cardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.primaryLight
                                                .withValues(alpha: 0.2)
                                            : const Color(0xFFECEBFF),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        courseCode,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isDark
                                              ? AppColors.primaryLight
                                              : const Color(0xFF3730A3),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isCompleted
                                          ? AppColors.successSoft
                                          : AppColors.warningSoft,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: TextStyle(
                                        color: isCompleted
                                            ? AppColors.successDark
                                            : AppColors.warningDark,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  color: context.textPrimary,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: context.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: context.borderColor),
                            boxShadow: cardShadow,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Due Date',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: context.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      dueDateText,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.bold,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Priority Level',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: context.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      priority,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? const Color(0xFFFBBF24)
                                            : const Color(0xFF78350F),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: context.borderColor),
                            boxShadow: cardShadow,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Attached Notes',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: context.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Remember to run valgrind before exporting the final C source files. Test edge cases with zero-burst processes.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: context.textSecondary,
                                  height: 1.5,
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
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        if (stored != null) {
                          storage.toggleAssignmentCompletion(stored.id);
                        } else {
                          setState(() {
                            _fallbackCompleted = !_fallbackCompleted;
                          });
                        }
                      },
                      icon: Icon(
                        isCompleted
                            ? Icons.replay_rounded
                            : Icons.check_circle_outline_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                      label: Text(
                        isCompleted
                            ? 'Mark as In Progress'
                            : 'Mark as Completed',
                        style: const TextStyle(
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
      },
    );
  }
}

Future<bool?> showDeleteAssignmentDialog(
  BuildContext context, {
  String assignmentTitle = 'Operating Systems Lab 3: Process Scheduling',
  int subtaskCount = 3,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (dialogContext) => DeleteAssignmentDialog(
      assignmentTitle: assignmentTitle,
      subtaskCount: subtaskCount,
    ),
  );
}

class DeleteAssignmentDialog extends StatelessWidget {
  final String assignmentTitle;
  final int subtaskCount;

  const DeleteAssignmentDialog({
    super.key,
    this.assignmentTitle = 'Operating Systems Lab 3: Process Scheduling',
    this.subtaskCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Dialog(
      backgroundColor: context.surfaceColor,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.dangerDark.withValues(alpha: 0.25)
                    : const Color(0xFFFDE8E8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_forever_outlined,
                color: isDark
                    ? const Color(0xFFFCA5A5)
                    : AppColors.dangerDark,
                size: 26,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Delete Assignment?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14.5,
                  color: context.textSecondary,
                  height: 1.45,
                ),
                children: [
                  TextSpan(
                    text: '"$assignmentTitle"',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  TextSpan(
                    text:
                        ' and its $subtaskCount subtask reminders will be permanently removed from local storage.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: context.dividerColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: context.textPrimary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This action cannot be undone.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: context.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: TextButton.styleFrom(
                        backgroundColor: context.dividerColor,
                        foregroundColor: context.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF3E36),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
