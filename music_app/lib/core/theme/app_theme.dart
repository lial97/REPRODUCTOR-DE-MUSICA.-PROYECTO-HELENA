import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemePreference { system, dark }

class ThemeController extends ChangeNotifier {
  static const _themePreferenceKey = 'theme_preference';

  AppThemePreference _preference = AppThemePreference.system;

  AppThemePreference get preference => _preference;
  bool get isFollowingSystem => _preference == AppThemePreference.system;
  bool get isDarkOnly => _preference == AppThemePreference.dark;
  ThemeMode get themeMode => _preference == AppThemePreference.dark
      ? ThemeMode.dark
      : ThemeMode.system;

  Future<void> loadPreference() async {
    final preferences = await SharedPreferences.getInstance();
    final rawValue = preferences.getString(_themePreferenceKey);

    if (rawValue == null) {
      return;
    }

    _preference = AppThemePreference.values.firstWhere(
      (value) => value.name == rawValue,
      orElse: () => AppThemePreference.system,
    );
    notifyListeners();
  }

  Future<void> setPreference(AppThemePreference value) async {
    if (_preference == value) {
      return;
    }

    _preference = value;
    notifyListeners();

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themePreferenceKey, value.name);
  }
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.accent,
    required this.accentMuted,
    required this.backgroundStart,
    required this.backgroundMiddle,
    required this.backgroundEnd,
    required this.surface,
    required this.surfaceStrong,
    required this.surfaceBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.playerShellStart,
    required this.playerShellEnd,
    required this.playerShadow,
    required this.playerBuffered,
    required this.miniPlayerStart,
    required this.miniPlayerEnd,
    required this.miniPlayerBorder,
    required this.miniPlayerBuffered,
    required this.miniPlayerProgress,
    required this.miniPlayerPrimaryIcon,
    required this.miniPlayerSecondaryIcon,
    required this.miniPlayerButtonBackground,
    required this.miniPlayerButtonForeground,
  });

  final Color accent;
  final Color accentMuted;
  final Color backgroundStart;
  final Color backgroundMiddle;
  final Color backgroundEnd;
  final Color surface;
  final Color surfaceStrong;
  final Color surfaceBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color playerShellStart;
  final Color playerShellEnd;
  final Color playerShadow;
  final Color playerBuffered;
  final Color miniPlayerStart;
  final Color miniPlayerEnd;
  final Color miniPlayerBorder;
  final Color miniPlayerBuffered;
  final Color miniPlayerProgress;
  final Color miniPlayerPrimaryIcon;
  final Color miniPlayerSecondaryIcon;
  final Color miniPlayerButtonBackground;
  final Color miniPlayerButtonForeground;

  @override
  ThemeExtension<AppPalette> copyWith({
    Color? accent,
    Color? accentMuted,
    Color? backgroundStart,
    Color? backgroundMiddle,
    Color? backgroundEnd,
    Color? surface,
    Color? surfaceStrong,
    Color? surfaceBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? playerShellStart,
    Color? playerShellEnd,
    Color? playerShadow,
    Color? playerBuffered,
    Color? miniPlayerStart,
    Color? miniPlayerEnd,
    Color? miniPlayerBorder,
    Color? miniPlayerBuffered,
    Color? miniPlayerProgress,
    Color? miniPlayerPrimaryIcon,
    Color? miniPlayerSecondaryIcon,
    Color? miniPlayerButtonBackground,
    Color? miniPlayerButtonForeground,
  }) {
    return AppPalette(
      accent: accent ?? this.accent,
      accentMuted: accentMuted ?? this.accentMuted,
      backgroundStart: backgroundStart ?? this.backgroundStart,
      backgroundMiddle: backgroundMiddle ?? this.backgroundMiddle,
      backgroundEnd: backgroundEnd ?? this.backgroundEnd,
      surface: surface ?? this.surface,
      surfaceStrong: surfaceStrong ?? this.surfaceStrong,
      surfaceBorder: surfaceBorder ?? this.surfaceBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      playerShellStart: playerShellStart ?? this.playerShellStart,
      playerShellEnd: playerShellEnd ?? this.playerShellEnd,
      playerShadow: playerShadow ?? this.playerShadow,
      playerBuffered: playerBuffered ?? this.playerBuffered,
      miniPlayerStart: miniPlayerStart ?? this.miniPlayerStart,
      miniPlayerEnd: miniPlayerEnd ?? this.miniPlayerEnd,
      miniPlayerBorder: miniPlayerBorder ?? this.miniPlayerBorder,
      miniPlayerBuffered: miniPlayerBuffered ?? this.miniPlayerBuffered,
      miniPlayerProgress: miniPlayerProgress ?? this.miniPlayerProgress,
      miniPlayerPrimaryIcon:
          miniPlayerPrimaryIcon ?? this.miniPlayerPrimaryIcon,
      miniPlayerSecondaryIcon:
          miniPlayerSecondaryIcon ?? this.miniPlayerSecondaryIcon,
      miniPlayerButtonBackground:
          miniPlayerButtonBackground ?? this.miniPlayerButtonBackground,
      miniPlayerButtonForeground:
          miniPlayerButtonForeground ?? this.miniPlayerButtonForeground,
    );
  }

  @override
  ThemeExtension<AppPalette> lerp(
    covariant ThemeExtension<AppPalette>? other,
    double t,
  ) {
    if (other is! AppPalette) {
      return this;
    }

    return AppPalette(
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentMuted: Color.lerp(accentMuted, other.accentMuted, t) ?? accentMuted,
      backgroundStart:
          Color.lerp(backgroundStart, other.backgroundStart, t) ??
          backgroundStart,
      backgroundMiddle:
          Color.lerp(backgroundMiddle, other.backgroundMiddle, t) ??
          backgroundMiddle,
      backgroundEnd:
          Color.lerp(backgroundEnd, other.backgroundEnd, t) ?? backgroundEnd,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceStrong:
          Color.lerp(surfaceStrong, other.surfaceStrong, t) ?? surfaceStrong,
      surfaceBorder:
          Color.lerp(surfaceBorder, other.surfaceBorder, t) ?? surfaceBorder,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      playerShellStart:
          Color.lerp(playerShellStart, other.playerShellStart, t) ??
          playerShellStart,
      playerShellEnd:
          Color.lerp(playerShellEnd, other.playerShellEnd, t) ?? playerShellEnd,
      playerShadow:
          Color.lerp(playerShadow, other.playerShadow, t) ?? playerShadow,
      playerBuffered:
          Color.lerp(playerBuffered, other.playerBuffered, t) ?? playerBuffered,
      miniPlayerStart:
          Color.lerp(miniPlayerStart, other.miniPlayerStart, t) ??
          miniPlayerStart,
      miniPlayerEnd:
          Color.lerp(miniPlayerEnd, other.miniPlayerEnd, t) ?? miniPlayerEnd,
      miniPlayerBorder:
          Color.lerp(miniPlayerBorder, other.miniPlayerBorder, t) ??
          miniPlayerBorder,
      miniPlayerBuffered:
          Color.lerp(miniPlayerBuffered, other.miniPlayerBuffered, t) ??
          miniPlayerBuffered,
      miniPlayerProgress:
          Color.lerp(miniPlayerProgress, other.miniPlayerProgress, t) ??
          miniPlayerProgress,
      miniPlayerPrimaryIcon:
          Color.lerp(miniPlayerPrimaryIcon, other.miniPlayerPrimaryIcon, t) ??
          miniPlayerPrimaryIcon,
      miniPlayerSecondaryIcon:
          Color.lerp(
            miniPlayerSecondaryIcon,
            other.miniPlayerSecondaryIcon,
            t,
          ) ??
          miniPlayerSecondaryIcon,
      miniPlayerButtonBackground:
          Color.lerp(
            miniPlayerButtonBackground,
            other.miniPlayerButtonBackground,
            t,
          ) ??
          miniPlayerButtonBackground,
      miniPlayerButtonForeground:
          Color.lerp(
            miniPlayerButtonForeground,
            other.miniPlayerButtonForeground,
            t,
          ) ??
          miniPlayerButtonForeground,
    );
  }
}

ThemeData buildLightTheme() {
  const palette = AppPalette(
    accent: Color(0xFF26FCD4),
    accentMuted: Color(0x1A26FCD4),
    backgroundStart: Color(0xFFFFFFFF),
    backgroundMiddle: Color(0xFFF6FFFC),
    backgroundEnd: Color(0xFFEFFFFA),
    surface: Color(0xFFF4FFFD),
    surfaceStrong: Color(0xFFE9FFFA),
    surfaceBorder: Color(0x3326FCD4),
    textPrimary: Color(0xFF10211E),
    textSecondary: Color(0xFF58706B),
    playerShellStart: Color(0xFFFFFFFF),
    playerShellEnd: Color(0xFFF1FFFC),
    playerShadow: Color(0x1326FCD4),
    playerBuffered: Color(0x3326FCD4),
    miniPlayerStart: Color(0xFF1B242C),
    miniPlayerEnd: Color(0xFF12181E),
    miniPlayerBorder: Color(0x0DFFFFFF),
    miniPlayerBuffered: Color(0x2EFFFFFF),
    miniPlayerProgress: Color(0xFF26FCD4),
    miniPlayerPrimaryIcon: Colors.white,
    miniPlayerSecondaryIcon: Colors.white70,
    miniPlayerButtonBackground: Color(0xFF26FCD4),
    miniPlayerButtonForeground: Colors.black,
  );

  return ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: palette.backgroundMiddle,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: Brightness.light,
    ),
    extensions: const [palette],
  );
}

ThemeData buildDarkTheme() {
  const palette = AppPalette(
    accent: Color(0xFF00FF96),
    accentMuted: Color(0x2900FF96),
    backgroundStart: Color(0xFF06110F),
    backgroundMiddle: Color(0xFF0A1714),
    backgroundEnd: Color(0xFF112420),
    surface: Color(0xFF13211D),
    surfaceStrong: Color(0xFF1A2D28),
    surfaceBorder: Color(0x3300FF96),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFAFD4CB),
    playerShellStart: Color(0xFF152420),
    playerShellEnd: Color(0xFF0C1714),
    playerShadow: Color(0x2200FF96),
    playerBuffered: Color(0x3300FF96),
    miniPlayerStart: Color(0xFF00FF96),
    miniPlayerEnd: Color(0xFF00D97F),
    miniPlayerBorder: Color(0x2BFFFFFF),
    miniPlayerBuffered: Color(0x4DFFFFFF),
    miniPlayerProgress: Color(0xFFFFFFFF),
    miniPlayerPrimaryIcon: Colors.white,
    miniPlayerSecondaryIcon: Colors.white,
    miniPlayerButtonBackground: Color(0xFF041B14),
    miniPlayerButtonForeground: Colors.white,
  );

  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: palette.backgroundMiddle,
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: Brightness.dark,
    ),
    extensions: const [palette],
  );
}

extension AppThemeContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;

  BoxDecoration get appBackgroundDecoration => BoxDecoration(
    gradient: LinearGradient(
      colors: [
        palette.backgroundStart,
        palette.backgroundMiddle,
        palette.backgroundEnd,
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  );
}
