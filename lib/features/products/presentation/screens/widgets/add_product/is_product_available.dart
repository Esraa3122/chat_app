import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/features/products/presentation/manager/add_cubit/product_cubit.dart';

class IsProductAvailable extends StatelessWidget {
  final ProductCubit cubit;
  const IsProductAvailable({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final available = cubit.isAvailable;
    return Row(children: [
      Icon(
          available
              ? Icons.check_circle_outline_rounded
              : Icons.remove_circle_outline_rounded,
          color: available ? const Color(0xff1BA576) : Colors.redAccent,
          size: 21),
      const SizedBox(width: 9),
      Expanded(
          child: Text(
              (available ? 'product_available' : 'product_sold_out').tr(),
              style: TextStyle(
                  fontSize: 15,
                  color: context.color.textColor,
                  fontWeight: FontWeight.w600))),
      Switch(
          value: available,
          onChanged: cubit.toggleAvailability,
          activeTrackColor: ColorsDark.bublechat,
          activeThumbColor: Colors.white),
    ]);
  }
}
