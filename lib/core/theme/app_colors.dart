import 'package:material_ui/material_ui.dart';

/// Palette and semantic color tokens for Notice 101 in Light & Dark modes.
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
    inkSecondary: Color(0xFF516670),
    inkMuted: Color(0xFF8396A0),
    surfaceBackground: Color(0xFFF8FAFB),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceReadCard: Color(0xFFF3F6F8),
    borderSubtle: Color(0xFFE2EBEF),
    borderUnread: Color(0xFF8AD2E3),
    error: Color(0xFFE5484D),
    errorTint: Color(0xFFFCECEC),
    snackbarBackground: Color(0xFF0F2530),
    snackbarForeground: Color(0xFFFFFFFF),
    skeletonBase: Color(0xFFE1E8EC),
    skeletonHighlight: Color(0xFFF1F5F7),
  );

  static const dark = AppColorTokens(
    primary: Color(0xFF22B8D6),
    primaryTint: Color(0xFF123440),
    inkPrimary: Color(0xFFECF4F7),
    inkSecondary: Color(0xFF9EB2BC),
    inkMuted: Color(0xFF6B7E88),
    surfaceBackground: Color(0xFF0B171E),
    surfaceCard: Color(0xFF132530),
    surfaceReadCard: Color(0xFF0F1E27),
    borderSubtle: Color(0xFF1E3440),
    borderUnread: Color(0xFF1F667C),
    error: Color(0xFFF26368),
    errorTint: Color(0xFF3A1B1E),
    snackbarBackground: Color(0xFF1B3340),
    snackbarForeground: Color(0xFFECF4F7),
    skeletonBase: Color(0xFF1A2D38),
    skeletonHighlight: Color(0xFF243B48),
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
