import 'package:chat_app/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

class MyColor extends ThemeExtension<MyColor> {
  const MyColor({
    required this.mainColor,
    required this.chatBackgroundColor,
    required this.onbordingWaveColor1,
    required this.onbordingWaveColor2,
    required this.bluePinkDark,
    required this.bluePinkLight,
    required this.textColor,
    required this.textFormBorder,
    required this.textSplashColor,
    required this.navBarbg,
    required this.popupMenu,
    required this.navBarSelectedTab,
    required this.containerShadow1,
    required this.containerShadow2,
    required this.containerLinear1,
    required this.containerLinear2,
    required this.circleAvatarBackgroundColor,
  });
  final Color? mainColor;
  final Color? chatBackgroundColor;
  final Color? onbordingWaveColor1;
  final Color? onbordingWaveColor2;
  final Color? bluePinkDark;
  final Color? bluePinkLight;
  final Color? textColor;
  final Color? textFormBorder;
  final Color? textSplashColor;
  final Color? navBarbg;
  final Color? popupMenu;
  final Color? navBarSelectedTab;
  final Color? containerShadow1;
  final Color? containerShadow2;
  final Color? containerLinear1;
  final Color? containerLinear2;
  final Color? circleAvatarBackgroundColor;

  @override
  MyColor copyWith({
    Color? mainColor,
    Color? chatBackgroundColor,
    Color? onbordingWaveColor1,
    Color? onbordingWaveColor2,
    Color? bluePinkDark,
    Color? bluePinkLight,
    Color? textColor,
    Color? textFormBorder,
    Color? textSplashColor,
    Color? navBarbg,
    Color? popupMenu,
    Color? navBarSelectedTab,
    Color? containerShadow1,
    Color? containerShadow2,
    Color? containerLinear1,
    Color? containerLinear2,
    Color? circleAvatarBackgroundColor,
  }) =>
      MyColor(
        mainColor: mainColor ?? this.mainColor,
        chatBackgroundColor: chatBackgroundColor ?? this.chatBackgroundColor,
        onbordingWaveColor1: onbordingWaveColor1 ?? this.onbordingWaveColor1,
        onbordingWaveColor2: onbordingWaveColor2 ?? this.onbordingWaveColor2,
        bluePinkDark: bluePinkDark ?? this.bluePinkDark,
        bluePinkLight: bluePinkLight ?? this.bluePinkLight,
        textColor: textColor ?? this.textColor,
        textFormBorder: textFormBorder ?? this.textFormBorder,
        textSplashColor: textSplashColor ?? this.textSplashColor,
        navBarbg: navBarbg ?? this.navBarbg,
        popupMenu: popupMenu ?? this.popupMenu,
        navBarSelectedTab: navBarSelectedTab ?? this.navBarSelectedTab,
        containerShadow1: containerShadow1 ?? this.containerShadow1,
        containerShadow2: containerShadow2 ?? this.containerShadow2,
        containerLinear1: containerLinear1 ?? this.containerLinear1,
        containerLinear2: containerLinear2 ?? this.containerLinear2,
        circleAvatarBackgroundColor:
            circleAvatarBackgroundColor ?? this.circleAvatarBackgroundColor,
      );

  @override
  MyColor lerp(covariant MyColor? other, double t) {
    if (other == null) return this;
    return MyColor(
      mainColor: Color.lerp(mainColor, other.mainColor, t),
      chatBackgroundColor:
          Color.lerp(chatBackgroundColor, other.chatBackgroundColor, t),
      onbordingWaveColor1:
          Color.lerp(onbordingWaveColor1, other.onbordingWaveColor1, t),
      onbordingWaveColor2:
          Color.lerp(onbordingWaveColor2, other.onbordingWaveColor2, t),
      bluePinkDark: Color.lerp(bluePinkDark, other.bluePinkDark, t),
      bluePinkLight: Color.lerp(bluePinkLight, other.bluePinkLight, t),
      textColor: Color.lerp(textColor, other.textColor, t),
      textFormBorder: Color.lerp(textFormBorder, other.textFormBorder, t),
      textSplashColor: Color.lerp(textSplashColor, other.textSplashColor, t),
      navBarbg: Color.lerp(navBarbg, other.navBarbg, t),
      popupMenu: Color.lerp(popupMenu, other.popupMenu, t),
      navBarSelectedTab:
          Color.lerp(navBarSelectedTab, other.navBarSelectedTab, t),
      containerShadow1: Color.lerp(containerShadow1, other.containerShadow1, t),
      containerShadow2: Color.lerp(containerShadow2, other.containerShadow2, t),
      containerLinear1: Color.lerp(containerLinear1, other.containerLinear1, t),
      containerLinear2: Color.lerp(containerLinear2, other.containerLinear2, t),
      circleAvatarBackgroundColor: Color.lerp(
          circleAvatarBackgroundColor, other.circleAvatarBackgroundColor, t),
    );
  }

  static const MyColor dark = MyColor(
    mainColor: ColorsDark.mainColor,
    chatBackgroundColor: ColorsDark.chatBackgroundColor,
    onbordingWaveColor1: ColorsDark.onbordingWaveColor1,
    onbordingWaveColor2: ColorsDark.onbordingWaveColor2,
    bluePinkDark: ColorsDark.blueDark,
    bluePinkLight: ColorsDark.blueLight1,
    textColor: ColorsDark.white,
    textFormBorder: ColorsDark.blueLight1,
    textSplashColor: ColorsDark.white,
    navBarbg: ColorsDark.navBarDark,
    navBarSelectedTab: ColorsDark.white,
    containerShadow1: ColorsDark.black1,
    containerShadow2: ColorsDark.black2,
    containerLinear1: ColorsDark.black1,
    containerLinear2: ColorsDark.black2,
    popupMenu: ColorsDark.popupMenuDark,
    circleAvatarBackgroundColor: ColorsDark.blueDark,
  );
  static const MyColor light = MyColor(
    mainColor: ColorsLight.mainColor,
    chatBackgroundColor: ColorsLight.chatBackgroundColor,
    onbordingWaveColor1: ColorsLight.onbordingWaveColor1,
    onbordingWaveColor2: ColorsLight.onbordingWaveColor2,
    bluePinkDark: ColorsLight.pinkDark,
    bluePinkLight: ColorsLight.pinkLight,
    textColor: ColorsLight.black,
    textFormBorder: ColorsLight.pinkLight,
    textSplashColor: ColorsDark.blueDark,
    navBarbg: ColorsLight.mainColor,
    navBarSelectedTab: ColorsLight.pinkDark,
    containerShadow1: ColorsLight.white,
    containerShadow2: ColorsLight.white,
    containerLinear1: ColorsLight.pinkDark,
    containerLinear2: ColorsLight.pinkLight,
    popupMenu: ColorsLight.mainColor,
    circleAvatarBackgroundColor: ColorsDark.bublechat,
  );
}
