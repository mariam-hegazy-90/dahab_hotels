import 'package:flutter/material.dart';

/// Every colour used in the app is written once, here.
/// Widgets never write a raw colour, they use AppColors.name.
class AppColors {
  const AppColors._();

  static const Color brand = Color(0xFF6C4BF4);
  static const Color brandDeep = Color(0xFF5B4BE0);
  static const Color brandLight = Color(0xFFA15CF7);
  static const Color ink = Color(0xFF1F2937);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color mapBlue = Color(0xFF1A73E8);
  static const Color approximatePin = Color(0xFFF5A524);
  static const Color favourite = Color(0xFFE53935);
  static const Color card = Colors.white;
  static const Color placeholder = Color(0xFFE0E0E0);
  static const Color shadow = Color(0x33000000);
  static const Color scrim = Color(0x59000000);
  static const Color scrimSoft = Color(0x26000000);
  static const Color scrimStrong = Color(0xBF000000);
  static const Color onImage = Color(0xF2FFFFFF);
  static const Color onImageMuted = Color(0xD9FFFFFF);
  static const Color onImageFaint = Color(0x8AFFFFFF);
  static const Color brandSoft = Color(0xFFF0ECFF);
  static const Color savedCopyBackground = Color(0xFFFFF4E0);
  static const Color savedCopyInk = Color(0xFF8A5A00);
}

/// Every text style used in the app is written once, here,
/// and the same styles are given to ThemeData in [AppTheme].
class AppTextStyles {
  const AppTextStyles._();

  static const TextStyle hero = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    height: 1.15,
    color: AppColors.ink,
  );
  static const TextStyle pageTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.ink,
  );
  static const TextStyle screenTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.ink,
  );
  static const TextStyle section = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: AppColors.ink,
  );
  static const TextStyle cardTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.bold,
    color: AppColors.ink,
  );
  static const TextStyle body = TextStyle(
    fontSize: 14,
    height: 1.5,
    color: AppColors.ink,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 13,
    color: AppColors.textMuted,
  );
  static const TextStyle label = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
  );
  static const TextStyle price = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: AppColors.brand,
  );
  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.card,
  );
  static const TextStyle chip = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const TextStyle onboardingTitle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    height: 1.2,
    color: AppColors.card,
  );
  static const TextStyle onImageSubtitle = TextStyle(
    fontSize: 16,
    height: 1.5,
    color: AppColors.onImageMuted,
  );
  static const TextStyle onImageTitle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: AppColors.card,
  );
}

/// The one place where the app's colours and text styles are put
/// into a ThemeData, so every Material widget can read them.
class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.brand),
      scaffoldBackgroundColor: AppColors.card,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displaySmall: AppTextStyles.hero,
        headlineMedium: AppTextStyles.pageTitle,
        headlineSmall: AppTextStyles.screenTitle,
        titleLarge: AppTextStyles.section,
        titleMedium: AppTextStyles.cardTitle,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.button,
        labelMedium: AppTextStyles.chip,
        labelSmall: AppTextStyles.label,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.ink,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.placeholder),
    );
  }
}
