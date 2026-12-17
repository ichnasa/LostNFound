import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

abstract class AppTheme {
  static ThemeData get light {
    return FlexThemeData.light(
      scheme: FlexScheme.tealM3,
      useMaterial3: true,
      surfaceMode: FlexSurfaceMode.levelSurfacesLowScaffold,
      blendLevel: 8,
      appBarStyle: FlexAppBarStyle.primary,
      subThemesData: const FlexSubThemesData(
        interactionEffects: true,
        tintedDisabledControls: true,
        blendOnLevel: 10,
        useM2StyleDividerInM3: true,
        defaultRadius: 12.0,
        inputDecoratorBorderType: FlexInputBorderType.outline,
        inputDecoratorIsFilled: true,
        inputDecoratorFillColor: Color(0xFFF6FAF9),
        inputDecoratorRadius: 12.0,
        cardRadius: 16.0,
        chipRadius: 10.0,
        dialogRadius: 20.0,
        filledButtonRadius: 12.0,
        outlinedButtonRadius: 12.0,
        elevatedButtonRadius: 12.0,
      ),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
    ).copyWith(
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        elevation: 1,
        margin: EdgeInsets.only(bottom: 10),
      ),
    );
  }
}
