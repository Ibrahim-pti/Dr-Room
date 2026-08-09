/// Spacing, radius and size scales.
///
/// Before the redesign the app had 557 loose `BorderRadius.circular` calls with
/// no two screens agreeing. Every measurement now comes from one of these
/// steps, which is what makes unrelated screens read as one app.
class AppDimens {
  AppDimens._();

  // ─── Spacing ──────────────────────────────────────────────
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Horizontal padding every screen body uses.
  static const double screenPadding = 20;

  /// Free space under scrollable content so the bottom bar never covers the
  /// last row.
  static const double bottomNavClearance = 96;

  // ─── Radius ───────────────────────────────────────────────
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 14;
  static const double radiusXl = 18;
  static const double radiusXxl = 24;
  static const double radiusPill = 999;

  // ─── Sizes ────────────────────────────────────────────────
  static const double buttonHeight = 52;
  static const double fieldHeight = 50;
  static const double avatarSm = 40;
  static const double avatarMd = 52;
  static const double avatarLg = 64;
  static const double listThumb = 56;
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 26;

  /// Hairline used for every card and field outline. Borders replace the
  /// shadows the old design leaned on.
  static const double borderWidth = 1;
}
