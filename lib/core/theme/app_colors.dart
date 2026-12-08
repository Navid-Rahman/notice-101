import 'package:material_ui/material_ui.dart';

/// Palette and semantic color tokens for Notice 101 in Light & Dark modes.
/// Built strictly around the brief's suggested palette:
/// #0891B2 (primary), #E6F6FA (tint), #0F2530 (dark ink/surface), #E5484D (error).
@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  const AppColorTokens({
    required this.primary,
    required this.primaryTint,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.surfaceBackground,
    required this.surfaceCard,
    required this.surfaceReadCard,
    required this.borderSubtle,
    required this.borderUnread,
    required this.error,
    required this.errorTint,
    required this.snackbarBackground,
    required this.snackbarForeground,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  final Color primary;
  final Color primaryTint;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color surfaceBackground;
  final Color surfaceCard;
  final Color surfaceReadCard;
  final Color borderSubtle;
  final Color borderUnread;
  final Color error;
  final Color errorTint;
  final Color snackbarBackground;
  final Color snackbarForeground;
  final Color skeletonBase;
  final Color skeletonHighlight;

  static const light = AppColorTokens(
    primary: Color(0xFF0891B2),
    primaryTint: Color(0xFFE6F6FA),
    inkPrimary: Color(0xFF0F2530),
    inkSecondary: Color(0xFF5A6B75),
    inkMuted: Color(0xFF94A3AD),
    surfaceBackground: Color(0xFFFFFFFF),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceReadCard: Color(0xFFFAFAFB),
    borderSubtle: Color(0xFFE5E9EC),
    borderUnread: Color(0xFFD5E9EF),
    error: Color(0xFFE5484D),
    errorTint: Color(0xFFFDECEC),
    snackbarBackground: Color(0xFF0F2530),
    snackbarForeground: Color(0xFFFFFFFF),
    skeletonBase: Color(0xFFE8ECEF),
    skeletonHighlight: Color(0xFFF4F6F8),
  );

  static const dark = AppColorTokens(
    primary: Color(0xFF0891B2),
    primaryTint: Color(0xFF163544),
    inkPrimary: Color(0xFFF3F7F9),
    inkSecondary: Color(0xFFA7B7C0),
    inkMuted: Color(0xFF6E828D),
    surfaceBackground: Color(0xFF0F2530),
    surfaceCard: Color(0xFF16303D),
    surfaceReadCard: Color(0xFF122935),
    borderSubtle: Color(0xFF234150),
    borderUnread: Color(0xFF285366),
    error: Color(0xFFE5484D),
    errorTint: Color(0xFF3A1E24),
    snackbarBackground: Color(0xFF1E3B4A),
    snackbarForeground: Color(0xFFF3F7F9),
    skeletonBase: Color(0xFF1A3644),
    skeletonHighlight: Color(0xFF234556),
  );

  @override
  AppColorTokens copyWith({
    Color? primary,
    Color? primaryTint,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? surfaceBackground,
    Color? surfaceCard,
    Color? surfaceReadCard,
    Color? borderSubtle,
    Color? borderUnread,
    Color? error,
    Color? errorTint,
    Color? snackbarBackground,
    Color? snackbarForeground,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) {
    return AppColorTokens(
      primary: primary ?? this.primary,
      primaryTint: primaryTint ?? this.primaryTint,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      surfaceBackground: surfaceBackground ?? this.surfaceBackground,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceReadCard: surfaceReadCard ?? this.surfaceReadCard,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderUnread: borderUnread ?? this.borderUnread,
      error: error ?? this.error,
      errorTint: errorTint ?? this.errorTint,
      snackbarBackground: snackbarBackground ?? this.snackbarBackground,
      snackbarForeground: snackbarForeground ?? this.snackbarForeground,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      surfaceBackground: Color.lerp(
        surfaceBackground,
        other.surfaceBackground,
        t,
      )!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceReadCard: Color.lerp(surfaceReadCard, other.surfaceReadCard, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderUnread: Color.lerp(borderUnread, other.borderUnread, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      snackbarBackground: Color.lerp(
        snackbarBackground,
        other.snackbarBackground,
        t,
      )!,
      snackbarForeground: Color.lerp(
        snackbarForeground,
        other.snackbarForeground,
        t,
      )!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(
        skeletonHighlight,
        other.skeletonHighlight,
        t,
      )!,
    );
  }
}
