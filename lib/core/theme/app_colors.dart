import 'package:flutter/material.dart';

/// The app's single source of colour.
///
/// The palette stays blue — the redesign changed layout and structure, not the
/// brand. Every screen reads from here (or from the `get*` helpers below when
/// the value has to follow the active brightness) so nothing is hard-coded.
class AppColors {
  AppColors._();

  // ─── Primary Blue ─────────────────────────────────────────
  static const Color primary = Color(0xFF2E86DE);
  static const Color primaryDark = Color(0xFF1B6FC2);
  static const Color primaryLight = Color(0xFF54A0FF);
  static const Color primarySoft = Color(0xFFDBECFF);

  // ─── Background (Light Mode) ──────────────────────────────
  static const Color backgroundLight = Color(0xFFF7F9FC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceLightSecondary = Color(0xFFF4F6FA);

  // ─── Background (Dark Mode) ───────────────────────────────
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color surfaceDarkSecondary = Color(0xFF273449);

  // ─── Text (Light Mode) ────────────────────────────────────
  static const Color textDark = Color(0xFF14203A);
  static const Color textMedium = Color(0xFF6B7590);
  static const Color textLight = Color(0xFFA3ABBF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ─── Text (Dark Mode) ─────────────────────────────────────
  static const Color textDarkBg = Color(0xFFF8FAFC);
  static const Color textMediumDarkBg = Color(0xFFCBD5E1);
  static const Color textLightDarkBg = Color(0xFF94A3B8);

  // ─── Status ───────────────────────────────────────────────
  static const Color success = Color(0xFF22A06B);
  static const Color warning = Color(0xFFF5A623);
  static const Color error = Color(0xFFE23A3A);
  static const Color info = Color(0xFF2E86DE);

  /// Rating stars and anything else that reads as "score".
  static const Color star = Color(0xFFF5A623);

  /// Reserved for the SOS button and the emergency banner only, so the signal
  /// keeps its meaning.
  static const Color emergency = Color(0xFFE23A3A);
  static const Color emergencyDark = Color(0xFFC22B2B);

  // ─── Lines ────────────────────────────────────────────────
  static const Color dividerLight = Color(0xFFF0F2F6);
  static const Color dividerDark = Color(0xFF273449);
  static const Color cardBorderLight = Color(0xFFECEFF4);
  static const Color cardBorderDark = Color(0xFF2C3A52);

  // ─── Brightness-aware helpers ─────────────────────────────
  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color getBackground(BuildContext context) =>
      _isDark(context) ? backgroundDark : backgroundLight;

  static Color getSurface(BuildContext context) =>
      _isDark(context) ? surfaceDark : surfaceLight;

  static Color getSurfaceSecondary(BuildContext context) =>
      _isDark(context) ? surfaceDarkSecondary : surfaceLightSecondary;

  static Color getTextTitle(BuildContext context) =>
      _isDark(context) ? textDarkBg : textDark;

  static Color getTextSubtitle(BuildContext context) =>
      _isDark(context) ? textMediumDarkBg : textMedium;

  static Color getTextMuted(BuildContext context) =>
      _isDark(context) ? textLightDarkBg : textLight;

  static Color getDivider(BuildContext context) =>
      _isDark(context) ? dividerDark : dividerLight;

  static Color getBorder(BuildContext context) =>
      _isDark(context) ? cardBorderDark : cardBorderLight;
}
