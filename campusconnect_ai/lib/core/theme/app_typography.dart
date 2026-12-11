import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Zyven Centralized Typography System
/// 
/// System Rule:
/// - Space Grotesk: App name, page titles, headings, section headings, card titles, statistics, and important highlights.
/// - DM Sans: Body text, descriptions, paragraphs, buttons, form fields, navigation labels, notifications, captions, and secondary information.
class AppTypography {
  // Font Families
  static String get spaceGroteskFamily => GoogleFonts.spaceGrotesk().fontFamily ?? 'Space Grotesk';
  static String get dmSansFamily => GoogleFonts.dmSans().fontFamily ?? 'DM Sans';

  // -------------------------------------------------------------
  // SPACE GROTESK STYLES
  // -------------------------------------------------------------

  /// App Name & Main Brand Wordmarks ("ZYVEN", "Zyven")
  static TextStyle appName({
    double fontSize = 26,
    FontWeight fontWeight = FontWeight.w900,
    Color? color,
    double? letterSpacing = -0.5,
    double? height,
  }) => GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Page & Screen Titles (Top app bars, screen main headers)
  static TextStyle pageTitle({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double? letterSpacing = -0.4,
    double? height,
  }) => GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Major Headings (Hero greetings, big modal headers)
  static TextStyle heading({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double? letterSpacing = -0.5,
    double? height,
  }) => GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Section Headings ("Featured Opportunities", "Quick Actions", etc.)
  static TextStyle sectionHeading({
    double fontSize = 17,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? letterSpacing = -0.2,
    double? height,
  }) => GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Card Titles (Opportunity cards, Team cards, Activity items)
  static TextStyle cardTitle({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? letterSpacing = -0.2,
    double? height,
  }) => GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Statistics, Metric Counts, KPIs ("98%", "12 Days", "45", etc.)
  static TextStyle statistic({
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double? letterSpacing = -0.5,
    double? height,
  }) => GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Important Highlights, Stat Badges, Key Metrics
  static TextStyle highlight({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? letterSpacing = -0.1,
    double? height,
  }) => GoogleFonts.spaceGrotesk(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  // -------------------------------------------------------------
  // DM SANS STYLES
  // -------------------------------------------------------------

  /// General Body Text
  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  /// Descriptions & Explanatory Texts
  static TextStyle description({
    double fontSize = 13.5,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height = 1.4,
    double? letterSpacing,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  /// Paragraph Text (Long form copy)
  static TextStyle paragraph({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height = 1.5,
    double? letterSpacing,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  /// Button Labels
  static TextStyle button({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? letterSpacing = 0.2,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Form Field Inputs & Labels
  static TextStyle formField({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Navigation Labels (Bottom bar, tabs, segments)
  static TextStyle navLabel({
    double fontSize = 11,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double? letterSpacing,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Notifications & Alerts
  static TextStyle notification({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height = 1.3,
    double? letterSpacing,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  /// Captions, Subtitles, Timestamps
  static TextStyle caption({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? letterSpacing,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Secondary Information (Meta tags, labels, chips)
  static TextStyle secondary({
    double fontSize = 12.5,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
  }) => GoogleFonts.dmSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );
}
