import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/config/routes/app_routes.dart';
import 'package:chat_app/core/enum/alert_enum.dart';
import 'package:chat_app/core/services/alert_service.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/features/sign_up/presentation/manager/sign_up_cubit/sign_up_cubit.dart';
import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/features/Login/presentation/screens/widgets/google_phone_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:chat_app/core/utils/app_images.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignUpCubit, SignUpState>(
      listenWhen: (_, state) =>
          state is GoogleSignInSuccess || state is GoogleSignInFailure,
      listener: (context, state) {
        if (state is GoogleSignInSuccess) {
          GoRouter.of(context).go(AppRoutes.home);
        } else if (state is GoogleSignInFailure) {
          AlertService().showAlert(
              context: context,
              subtitle: state.errorMessage,
              status: AlertStatus.error);
        }
      },
      builder: (context, state) => OutlinedButton.icon(
        onPressed: state is GoogleSignInLoading || state is SignUpLoading
            ? null
            : () {
                final cubit = context.read<SignUpCubit>();
                FocusScope.of(context).unfocus();
                cubit.signInWithGoogle(() async {
                  if (!context.mounted) return null;
                  return showDialog<PhoneNumber>(
                      context: context,
                      builder: (_) => GooglePhoneDialog(
                          phone: cubit.phoneController.text,
                          code: cubit.selectedCountryCode));
                });
              },
        icon: state is GoogleSignInLoading
            ? const SizedBox.square(
                dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Image.asset(
                AppImages.googleLogoImg,
                height: 24.h,
              ),
        label: CustomTextWidget(
          text: 'sign_in_with_google'.tr(),
          textStyle: TextStyle(
              color: context.scheme.onSurface,
              fontSize: FontDetails.fontSizeM,
              fontWeight: FontDetails.mediumFontWeight),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: context.scheme.surfaceContainerHighest,
          side: BorderSide.none,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      ),
    );
  }
}
