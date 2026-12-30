import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/profile/presentation/manager/cubit/profile_cubit.dart';
import 'package:chat_app/features/profile/presentation/screens/widgets/edit_profile_bottom_sheet.dart';
import 'package:chat_app/features/sign_up/data/models/user_model.dart';
import 'package:chat_app/shared_widgets/buttons/elevated_btn_widget.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ActionEditButtons extends StatelessWidget {
  const ActionEditButtons({
    super.key,
    required this.formKey,
    required this.countryCode,
    required this.widget,
    required this.nameController,
    required this.phoneController,
    required this.genderController,
    required this.birthdayController,
    required this.emailController,
  });

  final String countryCode;
  final GlobalKey<FormState> formKey;
  final CreateBottomSheet widget;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController genderController;
  final TextEditingController birthdayController;
  final TextEditingController emailController;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CustomElevatedButtonWidget(
            style: ElevatedButton.styleFrom(
              foregroundColor: context.scheme.onSurface,
              backgroundColor: context.scheme.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r)),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context),
            btnWidth: 0.w,
            btnHeight: 50.h,
            text: 'cancel'.tr(),
            textStyle: TextStyle(
              color: context.scheme.onSurface,
              fontSize: FontDetails.fontSizeS,
              fontWeight: FontDetails.semiBoldFontWeight,
            ),
          ),
        ),
        SizedBox(width: 20.w),
        Expanded(
          child: CustomElevatedButtonWidget(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorsDark.bublechat,
              foregroundColor: ColorsDark.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r)),
              elevation: 0,
            ),
            onPressed: () async {
              final profile = context.read<ProfileCubit>();
              if (profile.state is ProfileUpdateLoading) return;
              if (formKey.currentState!.validate()) {
                final number =
                    PhoneNumber.parse(phoneController.text, countryCode);
                if (number == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('enter_valid_number'.tr())));
                  return;
                }
                final updatedUser = UserModel(
                  uid: widget.currentUser.uid,
                  name: nameController.text,
                  phone: number.national,
                  gender: genderController.text,
                  birthday: birthdayController.text,
                  email: emailController.text,
                  countryCode: countryCode,
                  profilePicUrl: widget.currentUser.profilePicUrl,
                );

                await profile.updateUserData(updatedUser);
                if (!context.mounted) return;
                final result = profile.state;
                if (result is ProfileUpdateError) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(result.message)));
                } else if (result is ProfileLoaded) {
                  Navigator.pop(context);
                }
              }
            },
            btnWidth: 0.w,
            btnHeight: 50.h,
            text: 'save'.tr(),
            textStyle: TextStyle(
              color: ColorsDark.white,
              fontSize: FontDetails.fontSizeS,
              fontWeight: FontDetails.semiBoldFontWeight,
            ),
          ),
        ),
      ],
    );
  }
}
