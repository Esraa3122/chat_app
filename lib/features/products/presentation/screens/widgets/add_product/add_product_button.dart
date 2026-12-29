import 'package:chat_app/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

class AddProductButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String title;
  final IconData icon;
  const AddProductButton(
      {super.key,
      required this.title,
      required this.onPressed,
      this.isLoading = false,
      this.icon = Icons.add_rounded});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: FilledButton.icon(
            onPressed: isLoading ? null : onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: ColorsDark.bublechat,
              foregroundColor: Colors.white,
              disabledBackgroundColor:
                  ColorsDark.bublechat.withValues(alpha: .55),
              disabledForegroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            icon: isLoading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : Icon(icon, size: 22),
            label: Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}
