import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/features/main/presentation/manager/main_cubit/main_cubit.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchItemAppBar extends StatelessWidget {
  const SearchItemAppBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40.h,
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: TextField(
        autofocus: true, 
        decoration: InputDecoration(
          hintText: 'search'.tr(),
          hintStyle: TextStyle(color: context.scheme.onSurfaceVariant),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          prefixIcon: Icon(CupertinoIcons.search, color: context.scheme.onSurfaceVariant, size: 20.sp),
        ),
        onChanged: (value) {
          context.read<MainCubit>().updateSearchQuery(value);
        },
      ),
    );
  }
}