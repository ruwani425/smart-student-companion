import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../models/student_profile.dart';
import '../theme/app_colors.dart';
import '../utils/local_image_helper.dart';

/// Displays the user's saved device photo, Google account photo, or fallback
/// avatar cleanly across light, dark, and offline states.
class ProfileAvatar extends StatelessWidget {
  final StudentProfile profile;
  final double size;
  final Color? fallbackBgColor;

  const ProfileAvatar({
    super.key,
    required this.profile,
    this.size = 46,
    this.fallbackBgColor,
  });

  static const String defaultAvatarUrl =
      'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=256&auto=format&fit=crop';

  @override
  Widget build(BuildContext context) {
    final fallbackWidget = Container(
      color: fallbackBgColor ??
          (context.isDark
              ? AppColors.primaryLight.withValues(alpha: 0.22)
              : AppColors.primarySoft),
      child: Icon(
        Icons.person_rounded,
        size: size * 0.5,
        color: context.primaryColor,
      ),
    );

    final fileProvider = localFileImageProvider(profile.avatarPath);
    Widget content;

    if (fileProvider != null) {
      content = Image(
        image: fileProvider,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallbackWidget,
      );
    } else if (profile.avatarBase64 != null &&
        profile.avatarBase64!.isNotEmpty) {
      try {
        content = Image.memory(
          base64Decode(profile.avatarBase64!),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackWidget,
        );
      } catch (_) {
        content = fallbackWidget;
      }
    } else if (profile.avatarUrl != null && profile.avatarUrl!.isNotEmpty) {
      content = Image.network(
        profile.avatarUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallbackWidget,
      );
    } else {
      content = Image.network(
        defaultAvatarUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallbackWidget,
      );
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: content,
      ),
    );
  }
}
