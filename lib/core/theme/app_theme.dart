import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_typography.dart';

/// The app is deliberately flat: depth comes from hairline borders and surface
/// contrast, never from shadows. Every Material component that ships with a
/// default elevation is zeroed here, and `shadowColor` is made transparent so
/// nothing can reintroduce one by accident.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(
        brightness: Brightness.light,
        background: AppColors.backgroundLight,
        surface: AppColors.surfaceLight,
        surfaceAlt: AppColors.surfaceLightSecondary,
        textTitle: AppColors.textDark,
        textBody: AppColors.textMedium,
        textMuted: AppColors.textLight,
        border: AppColors.cardBorderLight,
        divider: AppColors.dividerLight,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        background: AppColors.backgroundDark,
        surface: AppColors.surfaceDark,
        surfaceAlt: AppColors.surfaceDarkSecondary,
        textTitle: AppColors.textDarkBg,
        textBody: AppColors.textMediumDarkBg,
        textMuted: AppColors.textLightDarkBg,
        border: AppColors.cardBorderDark,
        divider: AppColors.dividerDark,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceAlt,
    required Color textTitle,
    required Color textBody,
    required Color textMuted,
    required Color border,
    required Color divider,
  }) {
    final isDark = brightness == Brightness.dark;

    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      // Kurdish letterforms for everything Material draws for us — dialogs,
      // snack bars, date pickers, unstyled TextFields — not just our widgets.
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      dividerColor: divider,
      // Kills the tonal tint Material 3 paints on scrolled/elevated surfaces,
      // which would otherwise read as a soft shadow.
      applyElevationOverlayColor: false,
      shadowColor: Colors.transparent,
      splashFactory: InkSparkle.splashFactory,

      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: AppColors.textOnPrimary,
        secondary: AppColors.primaryLight,
        onSecondary: AppColors.textOnPrimary,
        surface: surface,
        onSurface: textTitle,
        surfaceContainerHighest: surfaceAlt,
        outline: border,
        outlineVariant: divider,
        error: AppColors.error,
        onError: Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.headingSm.copyWith(color: textTitle),
        iconTheme: IconThemeData(color: textTitle, size: AppDimens.iconMd),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceAlt,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.lg,
          vertical: AppDimens.md,
        ),
        border: outline(Colors.transparent, 0),
        enabledBorder: outline(border, AppDimens.borderWidth),
        focusedBorder: outline(AppColors.primary, 1.4),
        errorBorder: outline(AppColors.error, AppDimens.borderWidth),
        focusedErrorBorder: outline(AppColors.error, 1.4),
        hintStyle: AppTypography.bodyMd.copyWith(color: textMuted),
        labelStyle: AppTypography.labelMd.copyWith(color: textBody),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnPrimary,
          disabledBackgroundColor: isDark ? surfaceAlt : AppColors.primarySoft,
          disabledForegroundColor: textMuted,
          minimumSize: const Size.fromHeight(AppDimens.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.xxl),
          textStyle: AppTypography.button,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(AppDimens.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.xxl),
          textStyle: AppTypography.button,
          side: const BorderSide(color: AppColors.primary, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTypography.labelMd,
        ),
      ),

      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusLg),
          side: BorderSide(color: border, width: AppDimens.borderWidth),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: surfaceAlt,
        selectedColor: AppColors.primary,
        side: BorderSide(color: border, width: AppDimens.borderWidth),
        labelStyle: AppTypography.labelSm.copyWith(color: textBody),
        secondaryLabelStyle:
            AppTypography.labelSm.copyWith(color: AppColors.textOnPrimary),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimens.radiusXxl),
          ),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: AppTypography.headingSm.copyWith(color: textTitle),
        contentTextStyle: AppTypography.bodyMd.copyWith(color: textBody),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? surfaceAlt : AppColors.textDark,
        contentTextStyle:
            AppTypography.bodyMd.copyWith(color: AppColors.textOnPrimary),
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: Colors.transparent,
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        elevation: 0,
        backgroundColor: surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: textMuted,
        labelStyle: AppTypography.labelMd,
        unselectedLabelStyle: AppTypography.bodyMd,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : (isDark ? textMuted : Colors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : surfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.transparent : border,
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: BorderSide(color: border, width: 1.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusSm - 2),
        ),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : textMuted,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: divider,
        thickness: AppDimens.borderWidth,
        space: 0,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: textBody,
        titleTextStyle: AppTypography.labelLg.copyWith(color: textTitle),
        subtitleTextStyle: AppTypography.bodySm.copyWith(color: textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.primarySoft,
      ),

      textTheme: TextTheme(
        headlineLarge: AppTypography.headingXL.copyWith(color: textTitle),
        headlineMedium: AppTypography.headingLg.copyWith(color: textTitle),
        headlineSmall: AppTypography.headingMd.copyWith(color: textTitle),
        titleLarge: AppTypography.headingSm.copyWith(color: textTitle),
        titleMedium: AppTypography.labelLg.copyWith(color: textTitle),
        titleSmall: AppTypography.labelMd.copyWith(color: textTitle),
        bodyLarge: AppTypography.bodyLg.copyWith(color: textBody),
        bodyMedium: AppTypography.bodyMd.copyWith(color: textBody),
        bodySmall: AppTypography.bodySm.copyWith(color: textMuted),
        labelLarge: AppTypography.labelLg.copyWith(color: textTitle),
        labelMedium: AppTypography.labelMd.copyWith(color: textBody),
        labelSmall: AppTypography.labelSm.copyWith(color: textMuted),
      ),
    );
  }
}
