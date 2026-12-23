import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/circular_icon_button.dart';
import '../../models/note.dart';
import '../../services/local_storage_service.dart';
import '../../services/note_ocr_service.dart';

class CreateNoteScreen extends StatefulWidget {
  final Note? existingNote;

  const CreateNoteScreen({super.key, this.existingNote});

  @override
  State<CreateNoteScreen> createState() => _CreateNoteScreenState();
}

class _CreateNoteScreenState extends State<CreateNoteScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late bool _isPinned;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingNote;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _contentController = TextEditingController(text: existing?.content ?? '');
    _isPinned = existing?.isPinned ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _scanWithSource(ImageSource source) async {
    setState(() => _isScanning = true);
    try {
      final extracted = await NoteOcrService.instance.scanTextFromImage(
        source: source,
      );
      if (!mounted) return;
      if (extracted == null) return;
      if (extracted.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No readable text detected in photo')),
        );
        return;
      }
      final current = _contentController.text.trim();
      _contentController.text =
          current.isEmpty ? extracted : '$current\n\n$extracted';
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Text scanned with ML Kit OCR')),
      );
    } on UnsupportedError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message ?? 'Note scanner is supported on Android/iOS mobile.',
          ),
        ),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      final msg = e.code == 'camera_access_denied'
          ? 'Camera permission denied. Allow Camera access in phone Settings.'
          : e.code == 'photo_access_denied'
          ? 'Gallery permission denied. Allow Photos access in phone Settings.'
          : 'Scan failed (${e.code}): ${e.message ?? 'Try another clear photo'}';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to scan text from image: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  void _showScannerSheet() {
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
                Icons.camera_alt_outlined,
                color: context.primaryColor,
              ),
              title: Text(
                'Scan with Camera (ML Kit)',
                style: TextStyle(color: context.textPrimary),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _scanWithSource(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.photo_library_outlined,
                color: context.primaryColor,
              ),
              title: Text(
                'Scan from Gallery Photo',
                style: TextStyle(color: context.textPrimary),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _scanWithSource(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a note title')),
      );
      return;
    }

    final content = _contentController.text.trim();
    final storage = LocalStorageService.instance;
    final existing = widget.existingNote;

    if (existing != null) {
      await storage.updateNote(
        existing.copyWith(
          title: title,
          content: content,
          updatedAt: 'Updated Today',
          isPinned: _isPinned,
        ),
      );
    } else {
      await storage.addNote(
        Note(
          id: storage.nextId('note'),
          courseCode: 'CS 202',
          title: title,
          content: content,
          updatedAt: 'Updated Today',
          isPinned: _isPinned,
        ),
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note saved locally')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final isEditing = widget.existingNote != null;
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
          isEditing ? 'Edit Note' : 'Create Note',
          style: TextStyle(
            color: context.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: CircularIconButton(
                icon: _isPinned
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
                onPressed: () => setState(() => _isPinned = !_isPinned),
                backgroundColor: _isPinned
                    ? (isDark
                          ? AppColors.primaryLight.withValues(alpha: 0.22)
                          : AppColors.primarySoft)
                    : context.surfaceColor,
                borderColor: _isPinned
                    ? (isDark
                          ? AppColors.primaryLight.withValues(alpha: 0.35)
                          : AppColors.primarySoft)
                    : context.borderColor,
                iconColor: _isPinned
                    ? (isDark ? AppColors.primaryLight : AppColors.primaryDark)
                    : context.textPrimary,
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
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.accentPurple.withValues(alpha: 0.22)
                                : AppColors.accentPurpleSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'CS 202 • Data Structures',
                            style: TextStyle(
                              color: isDark
                                  ? const Color(0xFFD8B4FE)
                                  : const Color(0xFF581C87),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Saved locally',
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Note Title',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _titleController,
                      style: TextStyle(
                        fontSize: 15,
                        color: context.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'e.g., Dijkstra vs Bellman-Ford',
                        hintStyle: TextStyle(
                          color: context.textSecondary,
                          fontSize: 14.5,
                        ),
                        filled: true,
                        fillColor: context.surfaceColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 15,
                        ),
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
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Content',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                        InkWell(
                          onTap: _isScanning ? null : _showScannerSheet,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primaryLight.withValues(alpha: 0.2)
                                  : AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_isScanning)
                                  SizedBox(
                                    width: 13,
                                    height: 13,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: context.primaryColor,
                                    ),
                                  )
                                else
                                  Icon(
                                    Icons.document_scanner_outlined,
                                    size: 15,
                                    color: context.primaryColor,
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  _isScanning ? 'Scanning...' : 'Scan Text',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppColors.primaryLight
                                        : AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _contentController,
                      maxLines: 9,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: context.textPrimary,
                        height: 1.5,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Write key definitions, formulas, or lecture takeaways...',
                        hintStyle: TextStyle(
                          color: context.textSecondary,
                          fontSize: 14.5,
                        ),
                        filled: true,
                        fillColor: context.surfaceColor,
                        contentPadding: const EdgeInsets.all(16),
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
                  onPressed: _saveNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Save Note',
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
}
