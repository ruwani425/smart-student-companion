import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/note.dart';
import '../../services/local_storage_service.dart';
import 'create_note_screen.dart';

class NoteDetailsScreen extends StatefulWidget {
  final String? noteId;

  const NoteDetailsScreen({super.key, this.noteId});

  @override
  State<NoteDetailsScreen> createState() => _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends State<NoteDetailsScreen> {
  bool _fallbackPinned = true;

  Note? _resolveNote(LocalStorageService storage) {
    if (widget.noteId != null) {
      for (final n in storage.notes) {
        if (n.id == widget.noteId) return n;
      }
    }
    return storage.notes.isNotEmpty ? storage.notes.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final note = _resolveNote(storage);
        final isPinned = note?.isPinned ?? _fallbackPinned;
        final badge = note != null
            ? '${note.courseCode} • Data Structures'
            : 'CS 202 • Data Structures';
        final updatedAt = note?.updatedAt ?? 'Updated Dec 17';
        final title = note?.title ?? 'Graph Traversal Cheat Sheet';
        final body = (note != null && note.id != 'n1')
            ? note.content
            : 'Breadth-First Search (BFS) explores neighbors level by level using a FIFO queue. Ideal for shortest path in unweighted graphs.';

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
              'Note Details',
              style: TextStyle(
                color: context.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            centerTitle: false,
            actions: [
              Center(
                child: CircularIconButton(
                  icon: isPinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  onPressed: () {
                    if (note != null) {
                      storage.toggleNotePin(note.id);
                    } else {
                      setState(() => _fallbackPinned = !_fallbackPinned);
                    }
                  },
                  backgroundColor: isPinned
                      ? (isDark
                            ? AppColors.primaryLight.withValues(alpha: 0.22)
                            : AppColors.primarySoft)
                      : context.surfaceColor,
                  borderColor: isPinned
                      ? (isDark
                            ? AppColors.primaryLight.withValues(alpha: 0.35)
                            : AppColors.primarySoft)
                      : context.borderColor,
                  iconColor: isPinned
                      ? (isDark ? AppColors.primaryLight : AppColors.primaryDark)
                      : context.textPrimary,
                  iconSize: 19,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: CircularIconButton(
                    icon: Icons.edit_outlined,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateNoteScreen(existingNote: note),
                      ),
                    ),
                    iconSize: 19,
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
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      padding: const EdgeInsets.all(20),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryLight.withValues(
                                          alpha: 0.22,
                                        )
                                      : AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  badge,
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.primaryLight
                                        : AppColors.primaryDark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                updatedAt,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: context.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            body,
                            style: TextStyle(
                              fontSize: 14,
                              color: context.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          if (note == null || note.id == 'n1') ...[
                            const SizedBox(height: 12),
                            Text(
                              'Depth-First Search (DFS) explores as far as possible along each branch before backtracking. Useful for topological sort, cycle detection, and connected components.',
                              style: TextStyle(
                                fontSize: 14,
                                color: context.textSecondary,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: context.dividerColor,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                'Time Complexity: O(V + E)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: context.textPrimary,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        if (note != null) {
                          await storage.deleteNote(note.id);
                        }
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Note deleted')),
                        );
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: isDark
                            ? const Color(0xFFFCA5A5)
                            : AppColors.dangerDark,
                        size: 19,
                      ),
                      label: Text(
                        'Delete Note',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? const Color(0xFFFCA5A5)
                              : AppColors.dangerDark,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.danger.withValues(alpha: 0.2)
                            : AppColors.dangerSurface,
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
