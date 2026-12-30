import 'package:chat_app/config/themes/assets_extension.dart';
import 'package:chat_app/config/themes/color_extension.dart';
import 'package:chat_app/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

ThemeData themeDark() => _buildTheme(Brightness.dark);
ThemeData themeLight() => _buildTheme(Brightness.light);

ThemeData _buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final palette = dark ? MyColor.dark : MyColor.light;
  final scheme = ColorScheme.fromSeed(
    brightness: brightness,
    seedColor: ColorsDark.bublechat,
    primary: dark ? const Color(0xff8cd9ff) : const Color(0xff095fa9),
    onPrimary: dark ? const Color(0xff002f4a) : Colors.white,
    surface: palette.mainColor,
    onSurface: palette.textColor,
    onSurfaceVariant: dark ? const Color(0xffc2cce0) : const Color(0xff505d71),
    surfaceContainer: dark ? const Color(0xff303949) : Colors.white,
    surfaceContainerHighest:
        dark ? const Color(0xff222b3a) : const Color(0xffedf3fa),
    outline: dark ? const Color(0xff8997ae) : const Color(0xff69768b),
  );
  // Material controls, sheets and inherited text must use the same brightness.
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    extensions: [palette, dark ? MyAssets.dark : MyAssets.light],
    hintColor: scheme.onSurfaceVariant,
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: TextStyle(color: scheme.onSurfaceVariant),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
      errorStyle: TextStyle(color: scheme.error),
    ),
    textTheme: TextTheme(
      displaySmall: TextStyle(fontSize: 14, color: scheme.onSurface),
      displayMedium: TextStyle(
          fontSize: 16, fontWeight: FontWeight.w500, color: scheme.primary),
    ),
  );
}
