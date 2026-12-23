import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/note.dart';
import '../../services/local_storage_service.dart';
import 'create_note_screen.dart';
import 'note_details_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _query = '';

  bool _matches(Note note) {
    if (_query.trim().isEmpty) return true;
    final q = _query.trim().toLowerCase();
    return note.courseCode.toLowerCase().contains(q) ||
        note.title.toLowerCase().contains(q) ||
        note.content.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final storage = LocalStorageService.instance;
    final isDark = context.isDark;

    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final filtered = storage.notes.where(_matches).toList();
        final pinned = filtered.where((n) => n.isPinned).toList();
        final recent = filtered.where((n) => !n.isPinned).toList();

        return Scaffold(
          backgroundColor: context.bgColor,
          appBar: AppBar(
            backgroundColor: context.bgColor,
            elevation: 0,
            scrolledUnderElevation: 0,
            leadingWidth: 60,
            titleSpacing: 4,
            leading: Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Center(
                child: CircularIconButton(
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Academic Notes',
                style: TextStyle(
                  color: context.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 19,
                ),
              ),
            ),
            centerTitle: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateNoteScreen(),
                      ),
                    ),
                    icon: const Icon(
                      Icons.note_add_outlined,
                      size: 17,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'New Note',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    style: TextStyle(
                      fontSize: 14.5,
                      color: context.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search notes by title or subject...',
                      hintStyle: TextStyle(
                        color: context.textSecondary,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: context.textSecondary,
                      ),
                      filled: true,
                      fillColor: context.surfaceColor,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: context.borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: context.borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: context.primaryColor,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  if (pinned.isEmpty && recent.isEmpty) ...[
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.note_alt_outlined,
                            size: 36,
                            color: context.textSecondary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No notes yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap + to create study notes or scan text with ML Kit.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (pinned.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Pinned',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(pinned.length, (i) {
                      final note = pinned[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i < pinned.length - 1 ? 14 : 0,
                        ),
                        child: _buildPinnedCard(context, note, isDark),
                      );
                    }),
                  ],
                  if (recent.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      'Recent Notes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(recent.length, (i) {
                      final note = recent[i];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i < recent.length - 1 ? 14 : 0,
                        ),
                        child: _buildRecentCard(context, note, isDark),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPinnedCard(BuildContext context, Note note, bool isDark) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NoteDetailsScreen(noteId: note.id)),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF232B45) : const Color(0xFFECEBFF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppColors.primaryLight.withValues(alpha: 0.35)
                : const Color(0xFFDAD7FF),
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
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
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.primaryLight.withValues(alpha: 0.22)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    note.courseCode,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.primaryLight
                          : AppColors.primaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(
                  Icons.push_pin_rounded,
                  color: context.primaryColor,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              note.title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              note.content,
              style: TextStyle(
                fontSize: 13.5,
                color: isDark ? context.textSecondary : AppColors.primaryDark,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              note.updatedAt,
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? AppColors.primaryLight : AppColors.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentCard(BuildContext context, Note note, bool isDark) {
    final isOs = note.courseCode.contains('301');
    if (isOs) {
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NoteDetailsScreen(noteId: note.id)),
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF153238) : const Color(0xFFDDFBF5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? AppColors.accentTealLight.withValues(alpha: 0.35)
                  : const Color(0xFFA7F3D0),
            ),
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
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.accentTealLight.withValues(alpha: 0.2)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      note.courseCode,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.accentTealLight
                            : AppColors.accentTealDark,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    note.updatedAt,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark
                          ? AppColors.accentTealLight
                          : AppColors.accentTealDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                note.title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                note.content,
                style: TextStyle(
                  fontSize: 13.5,
                  color: isDark
                      ? context.textSecondary
                      : const Color(0xFF064E3B),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NoteDetailsScreen(noteId: note.id)),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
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
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.accentPurple.withValues(alpha: 0.22)
                        : const Color(0xFFF5E8FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    note.courseCode,
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFD8B4FE)
                          : const Color(0xFF6D28D9),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  note.updatedAt,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              note.title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              note.content,
              style: TextStyle(
                fontSize: 13.5,
                color: context.textSecondary,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
