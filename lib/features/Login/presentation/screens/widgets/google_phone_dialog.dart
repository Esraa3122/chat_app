import 'package:chat_app/core/validations/phone_number.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class GooglePhoneDialog extends StatefulWidget {
  final String phone;
  final String code;
  const GooglePhoneDialog({super.key, required this.phone, required this.code});
  @override
  State<GooglePhoneDialog> createState() => _GooglePhoneDialogState();
}

class _GooglePhoneDialogState extends State<GooglePhoneDialog> {
  late final controller = TextEditingController(text: widget.phone);
  late String code = widget.code;
  bool invalid = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _submit() {
    final number = PhoneNumber.parse(controller.text, code);
    if (number == null) {
      setState(() => invalid = true);
      return;
    }
    Navigator.pop(context, number);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
          scrollable: true,
          title: Text('enter_phone_number'.tr()),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('google_profile_phone'.tr()),
            const SizedBox(height: 14),
            TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.phone,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    errorText: invalid ? 'enter_valid_number'.tr() : null,
                    prefixIcon: CountryCodePicker(
                        initialSelection: code,
                        padding: EdgeInsets.zero,
                        showFlag: false,
                        onChanged: (value) =>
                            setState(() => code = value.dialCode ?? code)))),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('cancel'.tr())),
            FilledButton(onPressed: _submit, child: Text('save'.tr())),
          ]);
}
