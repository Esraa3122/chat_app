import 'package:chat_app/features/products/presentation/screens/widgets/products/circle_button_app_bar_products_screen.dart';
import 'package:flutter/material.dart';

class CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const CircleButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return CircleButtonAppBarProductsScreen(
      icon: icon,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onTap: onTap,
    );
  }
}
