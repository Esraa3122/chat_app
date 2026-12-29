import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:flutter/material.dart';

class CircleButtonAppBarProductsScreen extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  const CircleButtonAppBarProductsScreen(
      {super.key, required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size.square(34),
          fixedSize: const Size.square(34),
          tapTargetSize: MaterialTapTargetSize.padded,
          backgroundColor: context.color.chatBackgroundColor,
        ),
        icon: Icon(icon, color: context.color.textColor, size: 18),
      ),
    );
  }
}
