import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

void showConfirmationSnackBar(BuildContext context, String message) {
  _showStatusSnackBar(
    context,
    message,
    icon: CupertinoIcons.checkmark_circle_fill,
    isSuccess: true,
  );
}

void showWarningSnackBar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  _showStatusSnackBar(
    context,
    message,
    icon: CupertinoIcons.exclamationmark_triangle_fill,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

void showUndoSnackBar(
  BuildContext context,
  String message, {
  required VoidCallback onUndo,
}) {
  _showStatusSnackBar(
    context,
    message,
    icon: CupertinoIcons.checkmark_circle_fill,
    isSuccess: true,
    actionLabel: 'UNDO',
    onAction: onUndo,
    duration: const Duration(seconds: 4),
  );
}

void _showStatusSnackBar(
  BuildContext context,
  String message, {
  required IconData icon,
  bool isSuccess = false,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 2),
}) {
  final iconColor = isSuccess ? context.accentText : context.primaryFill;
  final tileColor = isSuccess
      ? context.accentText.withValues(alpha: 0.16)
      : context.onPrimaryFill.withValues(alpha: 0.08);

  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: context.surfaceElevated,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: context.divider, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  message,
                  style: TextStyle(
                    color: context.primaryFill,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: 14),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onAction,
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Text(
                        actionLabel,
                        style: TextStyle(
                          color: context.primaryFill,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      duration: duration,
      margin: const EdgeInsets.only(bottom: 15, left: 16, right: 16),
    ),
  );
}
