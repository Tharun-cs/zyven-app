import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Zyven Official Admin UI Color Palette
/// Aligned with the project's clean warm light theme
class AdminColors {
  // Primary Admin Canvas & Surfaces
  static const Color background = AppColors.background; // 0xFFFAF9F8
  static const Color card = AppColors.card; // 0xFFFFFFFF
  static const Color elevated = AppColors.card; // 0xFFFFFFFF
  static const Color surface = Color(0xFFF7F8FC);
  static const Color surfaceMuted = AppColors.surfaceMuted; // 0xFFF5F2EE

  // Primary Orange Brand Accents (Zyven Warm Orange)
  static const Color primary = AppColors.primary; // 0xFFFF5E36
  static const Color secondaryOrange = AppColors.coralEnd; // 0xFFFF8E53
  static const Color primaryDeep = AppColors.primaryDeep; // 0xFFE84B20
  static const Color orangeGlow = Color(0x24FF5E36);

  // Typography (Deep Charcoal & Muted Slate)
  static const Color textPrimary = AppColors.textPrimary; // 0xFF1A1A1E
  static const Color textSecondary = AppColors.textSecondary; // 0xFF6E6A78
  static const Color textMuted = AppColors.textMuted; // 0xFFA49FB0

  // Borders & Dividers
  static const Color border = AppColors.border; // 0xFFEFEBE6
  static const Color borderSubtle = AppColors.borderSubtle; // 0xFFF6F3EF
  static const Color divider = AppColors.divider; // 0xFFF0EBE5

  // Status Tones (Matching project light theme)
  static const Color success = AppColors.successText; // 0xFF15803D
  static const Color successBg = AppColors.successLight; // 0xFFE8FDF0
  static const Color warning = AppColors.warningText; // 0xFFB45309
  static const Color warningBg = AppColors.warningLight; // 0xFFFFFBEB
  static const Color error = AppColors.errorText; // 0xFFB91C1C
  static const Color errorBg = AppColors.errorLight; // 0xFFFEE2E2
  static const Color info = AppColors.infoBlue; // 0xFF2B7FFF
  static const Color infoBg = AppColors.infoBlueLight; // 0xFFEAF2FF
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleBg = Color(0xFFF3E8FF);

  // Soft Pastel Category Colors (exact matches to student theme)
  static const Color pastelOrangeBg = AppColors.pastelOrangeBg;
  static const Color pastelBlueBg = AppColors.pastelBlueBg;
  static const Color pastelPinkBg = AppColors.pastelPinkBg;
  static const Color pastelGreenBg = AppColors.pastelGreenBg;
  static const Color lavender = AppColors.lavender;
  static const Color lavenderBorder = AppColors.lavenderBorder;

  // Gradients
  static const LinearGradient primaryGradient = AppColors.primaryGradient;

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFFDFCFB)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
