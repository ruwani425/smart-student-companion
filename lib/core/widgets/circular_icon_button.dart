import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Circular icon button commonly used in screen AppBars (back, close, edit, delete).
class CircularIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final double size;
  final double iconSize;

  const CircularIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.size = 40,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ?? context.surfaceColor,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor ?? context.borderColor),
        ),
        child: Icon(
          icon,
          color: iconColor ?? context.textPrimary,
          size: iconSize,
        ),
      ),
    );
  }
}
