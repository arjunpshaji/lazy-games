import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Refined modern toast notification using the portfolio color ramp.
class AppSnackBar {
  static void showError(BuildContext context, String message) {
    final c = galleryColors(context);
    _show(context, message, c.accent, Icons.error_outline_rounded);
  }

  static void showSuccess(BuildContext context, String message) {
    final c = galleryColors(context);
    _show(context, message, c.success, Icons.check_circle_outline_rounded);
  }

  static void showInfo(BuildContext context, String message) {
    final c = galleryColors(context);
    _show(context, message, c.info, Icons.info_outline_rounded);
  }

  static void _show(
    BuildContext context,
    String message,
    Color accentColor,
    IconData icon,
  ) {
    final c = galleryColors(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 88),
        duration: const Duration(seconds: 3),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: BorderRadius.circular(AppTheme.radiusControl),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.45),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: accentColor, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: bodyStyle(
                    context,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: c.bone,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
