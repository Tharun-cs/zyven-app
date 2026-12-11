import 'package:flutter/material.dart';

class AppColors {
  // Primary Brand Warm Orange Accents (Zyven Official Theme)
  static const Color primary = Color(0xFFFF5E36);
  static const Color primaryDeep = Color(0xFFE84B20);
  static const Color primaryLight = Color(0xFFFF8261);
  static const Color accentPurple = Color(0xFFFF6F4A);
  static const Color royalPurple = Color(0xFFD63B12);
  
  // Accent & Secondary Highlights
  static const Color coral = Color(0xFFFF5E36);
  static const Color coralEnd = Color(0xFFFF8E53);
  static const Color accentPink = Color(0xFFFF6F8B);
  static const Color candyCoral = Color(0xFFFF5E36);

  // Backgrounds: Clean Warm Canvas & Cards
  static const Color background = Color(0xFFFAF9F8);
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardSoft = Color(0xFFFDFCFB);
  static const Color surfaceMuted = Color(0xFFF5F2EE);
  
  // Warm Peach Accents (formerly Lavender)
  static const Color lavender = Color(0xFFFFF1EB);
  static const Color lavenderBorder = Color(0xFFFFDED3);
  static const Color lavenderSoft = Color(0xFFFFF7F4);
  static const Color lavenderSurface = Color(0xFFFFF3EE);

  // Typography: Deep Charcoal & Muted Slates
  static const Color textPrimary = Color(0xFF1A1A1E);
  static const Color textSecondary = Color(0xFF6E6A78);
  static const Color textMuted = Color(0xFFA49FB0);
  static const Color textLight = Color(0xFFFFFFFF);

  // Borders & Dividers
  static const Color border = Color(0xFFEFEBE6);
  static const Color borderSubtle = Color(0xFFF6F3EF);
  static const Color divider = Color(0xFFF0EBE5);

  // Dark Mode Tokens (Deep Charcoal & Warm Amber/Orange Accents)
  static const Color darkBackground = Color(0xFF121115);
  static const Color darkCard = Color(0xFF1B1A20);
  static const Color darkCardSoft = Color(0xFF24222B);
  static const Color darkSurfaceMuted = Color(0xFF2C2A35);
  static const Color darkBorder = Color(0xFF383543);
  static const Color darkDivider = Color(0xFF312E3B);
  static const Color darkTextPrimary = Color(0xFFF9F8FC);
  static const Color darkTextSecondary = Color(0xFFB5B0C2);
  static const Color darkTextMuted = Color(0xFF7F7B8D);

  // Soft Pastel Category & Squircle Colors
  static const Color pastelBlueBg = Color(0xFFEBF4FE);
  static const Color pastelBlueIcon = Color(0xFF38BDF8);
  static const Color pastelBlueText = Color(0xFF0284C7);

  static const Color pastelPinkBg = Color(0xFFFFEBF0);
  static const Color pastelPinkIcon = Color(0xFFFB7185);
  static const Color pastelPinkText = Color(0xFFE11D48);

  static const Color pastelOrangeBg = Color(0xFFFFF1EB);
  static const Color pastelOrangeIcon = Color(0xFFFF7043);
  static const Color pastelOrangeText = Color(0xFFFF5E36);

  static const Color pastelGreenBg = Color(0xFFE8FBF0);
  static const Color pastelGreenIcon = Color(0xFF4ADE80);
  static const Color pastelGreenText = Color(0xFF16A34A);

  static const Color pastelPurpleBg = Color(0xFFFFF1EB);
  static const Color pastelPurpleIcon = Color(0xFFFF7043);
  static const Color pastelPurpleText = Color(0xFFFF5E36);

  // Aliases for Tag Squircle Colors
  static const Color tagBlueBg = pastelBlueBg;
  static const Color tagBlueText = pastelBlueText;
  static const Color tagPinkBg = pastelPinkBg;
  static const Color tagPinkText = pastelPinkText;
  static const Color tagMintBg = pastelGreenBg;
  static const Color tagMintText = pastelGreenText;
  static const Color tagAmberBg = pastelOrangeBg;
  static const Color tagAmberText = pastelOrangeText;
  static const Color tagLilacBg = pastelPurpleBg;
  static const Color tagLilacText = pastelPurpleText;

  // Status & Utility Colors
  static const Color success = Color(0xFF22C55E);
  static const Color successLight = Color(0xFFE8FDF0);
  static const Color successText = Color(0xFF15803D);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color warningText = Color(0xFFB45309);

  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color errorText = Color(0xFFB91C1C);

  static const Color infoBlue = Color(0xFF2B7FFF);
  static const Color infoBlueLight = Color(0xFFEAF2FF);

  // Category Badges Aliases
  static const Color catHackathon = Color(0xFFFF5E36);
  static const Color catHackathonBg = Color(0xFFFFF1EB);
  static const Color catInternship = Color(0xFF0284C7);
  static const Color catInternshipBg = Color(0xFFEBF4FE);
  static const Color catEvent = Color(0xFFE11D48);
  static const Color catEventBg = Color(0xFFFFEBF0);
  static const Color catScholarship = Color(0xFFD97706);
  static const Color catScholarshipBg = Color(0xFFFEF5E7);

  // Warm Orange & Peach Gradients
  static const LinearGradient ctaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF7E58),
      Color(0xFFFF4E22),
    ],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF7E58),
      Color(0xFFFF4E22),
    ],
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFFF8261),
      Color(0xFFFF5E36),
    ],
  );

  static const LinearGradient sunsetCtaGradient = sunsetGradient;

  static const LinearGradient heroPurpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF8261),
      Color(0xFFE84B20),
    ],
  );

  static const LinearGradient bgMeshGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFFAF9F8),
      Color(0xFFF7F4F0),
    ],
  );

  // Soft Shadows with Warm Tint
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: const Color(0xFFFF5E36).withValues(alpha: 0.08),
      blurRadius: 18,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> get softCardShadow => softShadow;

  static List<BoxShadow> get cardGlow => [
    BoxShadow(
      color: const Color(0xFFFF5E36).withValues(alpha: 0.18),
      blurRadius: 24,
      spreadRadius: 2,
      offset: const Offset(0, 8),
    ),
  ];
}

extension ThemeColorExtension on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.darkBackground : AppColors.background;
  Color get cardBg => isDark ? AppColors.darkCard : AppColors.card;
  Color get cardSoftBg => isDark ? AppColors.darkCardSoft : AppColors.cardSoft;
  Color get textPrimaryColor => isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
  Color get textSecondaryColor => isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
  Color get textMutedColor => isDark ? AppColors.darkTextMuted : AppColors.textMuted;
  Color get borderColor => isDark ? AppColors.darkBorder : AppColors.border;
  Color get dividerColor => isDark ? AppColors.darkDivider : AppColors.divider;
}

