import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:flutter/material.dart';

class ActionItemAddPostBottomSheet extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final VoidCallback? onTap;
  final bool loading;
  const ActionItemAddPostBottomSheet(
      {super.key,
      required this.icon,
      required this.text,
      required this.color,
      required this.onTap,
      this.loading = false});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        foregroundColor: context.color.textColor,
        backgroundColor: color.withValues(alpha: .10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      onPressed: onTap,
      icon: loading
          ? SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(color: color, strokeWidth: 2))
          : Icon(icon, size: 21, color: color),
      label: Text(text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    );
  }
}
