import 'package:flutter/material.dart';

void selectBirthday(
    BuildContext context, TextEditingController birthdayController) async {
  final DateTime? pickedDate = await showDatePicker(
    context: context,
    initialDate: DateTime(2000, 1, 1),
    firstDate: DateTime(1920),
    lastDate: DateTime.now(),
  );

  if (pickedDate != null) {
    String formattedDate =
        "${pickedDate.day.toString().padLeft(2, '0')}/${pickedDate.month.toString().padLeft(2, '0')}/${pickedDate.year}";

    birthdayController.text = formattedDate;
  }
}
