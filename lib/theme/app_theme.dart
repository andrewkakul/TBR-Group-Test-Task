import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const TextStyle screenTitle = TextStyle(
    color: AppColors.title,
    fontSize: 24,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  static const TextStyle sectionTitle = TextStyle(
    color: AppColors.title,
    fontSize: 20,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle missionDate = TextStyle(
    color: AppColors.accent,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.15,
  );

  static const TextStyle missionTime = TextStyle(
    color: AppColors.caption,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.15,
  );

  static const TextStyle missionTitle = TextStyle(
    color: AppColors.title,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  static const TextStyle missionSubtitle = TextStyle(
    color: AppColors.caption,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.15,
  );

  static const TextStyle wikiLink = TextStyle(
    color: AppColors.accent,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle body = TextStyle(
    color: AppColors.caption,
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle errorTitle = TextStyle(
    color: AppColors.title,
    fontSize: 20,
    fontWeight: FontWeight.w500,
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    colorScheme: base.colorScheme.copyWith(
      brightness: Brightness.dark,
      primary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: AppTextStyles.screenTitle,
      headlineMedium: AppTextStyles.sectionTitle,
      bodyLarge: AppTextStyles.missionTitle,
      bodyMedium: AppTextStyles.body,
    ),
  );
}