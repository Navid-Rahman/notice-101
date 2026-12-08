import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_spacing.dart';

/// Builds Light and Dark [ThemeData] using [AppColorTokens] and [AppSpacing].
abstract final class AppTheme {
  static ThemeData get light => _buildTheme(
    brightness: Brightness.light,
    tokens: AppColorTokens.light,
    spacing: AppSpacing.standard,
  );

  static ThemeData get dark => _buildTheme(
    brightness: Brightness.dark,
    tokens: AppColorTokens.dark,
    spacing: AppSpacing.standard,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColorTokens tokens,
    required AppSpacing spacing,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: isDark ? tokens.inkPrimary : Colors.white,
      primaryContainer: tokens.primaryTint,
      onPrimaryContainer: tokens.primary,
      secondary: tokens.primary,
      onSecondary: Colors.white,
      error: tokens.error,
      onError: Colors.white,
      errorContainer: tokens.errorTint,
      onErrorContainer: tokens.error,
      surface: tokens.surfaceCard,
      onSurface: tokens.inkPrimary,
      surfaceContainerHighest: tokens.surfaceReadCard,
      onSurfaceVariant: tokens.inkSecondary,
      outline: tokens.borderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.surfaceBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.surfaceBackground,
        foregroundColor: tokens.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: tokens.inkPrimary,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.cardRadius),
          side: BorderSide(color: tokens.borderSubtle),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surfaceCard,
        selectedColor: tokens.primary,
        side: BorderSide(color: tokens.borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.chipRadius),
        ),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: tokens.inkSecondary,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.xs,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.snackbarBackground,
        contentTextStyle: TextStyle(
          color: tokens.snackbarForeground,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: tokens.primaryTint,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.md),
        ),
      ),
      textTheme: TextTheme(
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: tokens.inkPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: tokens.inkPrimary,
          height: 1.3,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: tokens.inkSecondary,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          color: tokens.inkMuted,
          height: 1.35,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: tokens.primary,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: tokens.primary,
        ),
      ),
      extensions: [tokens, spacing],
    );
  }
}

/// Convenient theme token accessors on [BuildContext].
extension BuildContextThemeX on BuildContext {
  AppColorTokens get colors => Theme.of(this).extension<AppColorTokens>()!;
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
