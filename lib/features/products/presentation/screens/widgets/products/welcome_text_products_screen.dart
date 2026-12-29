import 'package:chat_app/config/routes/app_routes.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:chat_app/core/utils/font_details.dart';
import 'package:chat_app/shared_widgets/custom_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class WelcomeTextProductsScreen extends StatelessWidget {
  const WelcomeTextProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(18.w, 4, 18.w, 16),
      padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 12, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            ColorsDark.blueDark,
            ColorsDark.bublechat,
            ColorsDark.blueLight2
          ],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextWidget(
                  text: 'market_sell'.tr(),
                  textStyle: TextStyle(
                    fontSize: 18.sp.clamp(16, 22),
                    fontWeight: FontDetails.boldFontWeight,
                    color: ColorsDark.white,
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () =>
                      GoRouter.of(context).push(AppRoutes.addProduct),
                  style: TextButton.styleFrom(
                    backgroundColor: ColorsDark.white,
                    foregroundColor: ColorsDark.blueDark,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text('add_product'.tr()),
                ),
              ],
            ),
          ),
          const ExcludeSemantics(child: _MarketBags()),
        ],
      ),
    );
  }
}

class _MarketBags extends StatelessWidget {
  const _MarketBags();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96.w.clamp(72, 110),
      height: 88,
      child: FittedBox(
        child: SizedBox(
          width: 100,
          height: 90,
          child: Stack(
            children: [
              const Center(
                  child: CircleAvatar(
                      radius: 45, backgroundColor: Colors.white12)),
              Positioned(
                  right: 0,
                  top: 0,
                  child: Transform.rotate(
                    angle: 0.2,
                    child: const Icon(Icons.shopping_bag_rounded,
                        size: 78,
                        color: ColorsDark.backgroundColorCircleButtonblue3),
                  )),
              Positioned(
                  bottom: 0,
                  left: 0,
                  child: Transform.rotate(
                    angle: -0.18,
                    child: const Stack(alignment: Alignment.center, children: [
                      Icon(Icons.shopping_bag_rounded,
                          size: 70, color: ColorsDark.white),
                      Padding(
                          padding: EdgeInsets.only(top: 14),
                          child: Icon(Icons.favorite_rounded,
                              size: 21, color: ColorsDark.bublechat)),
                    ]),
                  )),
              const Icon(Icons.auto_awesome_rounded,
                  color: ColorsDark.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
