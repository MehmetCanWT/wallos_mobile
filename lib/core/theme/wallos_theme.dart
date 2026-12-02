import 'package:material_ui/material_ui.dart';

class WallosCustomColors {
  const WallosCustomColors({this.mainColor, this.accentColor, this.hoverColor});

  final String? mainColor;
  final String? accentColor;
  final String? hoverColor;

  factory WallosCustomColors.fromJson(Map<String, dynamic> json) {
    return WallosCustomColors(
      mainColor: json['main_color']?.toString(),
      accentColor: json['accent_color']?.toString(),
      hoverColor: json['hover_color']?.toString(),
    );
  }
}

class WallosAccentColors {
  const WallosAccentColors({
    required this.main,
    required this.accent,
    required this.hover,
  });

  final Color main;
  final Color accent;
  final Color hover;

  static const WallosAccentColors blue = WallosAccentColors(
    main: Color(0xFF2563EB),
    accent: Color(0xFF93C5FD),
    hover: Color(0xFF1D4ED8),
  );

  static const WallosAccentColors green = WallosAccentColors(
    main: Color(0xFF6B8E23),
    accent: Color(0xFF9ACD32),
    hover: Color(0xFF556B2F),
  );

  static const WallosAccentColors purple = WallosAccentColors(
    main: Color(0xFF6D4AFF),
    accent: Color(0xFFB086FF),
    hover: Color(0xFF5E42CD),
  );

  static const WallosAccentColors red = WallosAccentColors(
    main: Color(0xFFF45A40),
    accent: Color(0xFFF79988),
    hover: Color(0xFFC73F29),
  );

  static const WallosAccentColors yellow = WallosAccentColors(
    main: Color(0xFFFFAE00),
    accent: Color(0xFFFAEA8F),
    hover: Color(0xFFCD930C),
  );

  static WallosAccentColors resolve(
    String themeKey, {
    WallosCustomColors? custom,
  }) {
    switch (themeKey.toLowerCase()) {
      case 'green':
        return green;
      case 'purple':
        return purple;
      case 'red':
        return red;
      case 'yellow':
        return yellow;
      case 'custom':
        final main = _parseHexColor(custom?.mainColor) ?? blue.main;
        final accent = _parseHexColor(custom?.accentColor) ?? blue.accent;
        final hover = _parseHexColor(custom?.hoverColor) ?? blue.hover;
        return WallosAccentColors(main: main, accent: accent, hover: hover);
      case 'blue':
      default:
        return blue;
    }
  }

  static Color? _parseHexColor(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      final parsed = int.tryParse('FF$cleaned', radix: 16);
      if (parsed != null) return Color(parsed);
    } else if (cleaned.length == 8) {
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return null;
  }
}

@immutable
class WallosPalette extends ThemeExtension<WallosPalette> {
  const WallosPalette({
    required this.main,
    required this.accent,
    required this.hover,
    required this.background,
    required this.headerBackground,
    required this.boxBackground,
    required this.boxBorder,
    required this.text,
    required this.textMuted,
    required this.textInverted,
    required this.inputBackground,
    required this.inputBorder,
    required this.surfaceHover,
    required this.error,
    required this.success,
    required this.warning,
  });

  final Color main;
  final Color accent;
  final Color hover;
  final Color background;
  final Color headerBackground;
  final Color boxBackground;
  final Color boxBorder;
  final Color text;
  final Color textMuted;
  final Color textInverted;
  final Color inputBackground;
  final Color inputBorder;
  final Color surfaceHover;
  final Color error;
  final Color success;
  final Color warning;

  static WallosPalette light(WallosAccentColors accentColors) => WallosPalette(
    main: accentColors.main,
    accent: accentColors.accent,
    hover: accentColors.hover,
    background: const Color(0xFFF2F4F8),
    headerBackground: const Color(0xFFFFFFFF),
    boxBackground: const Color(0xFFFFFFFF),
    boxBorder: const Color(0xFFE7EAF0),
    text: const Color(0xFF1C2434),
    textMuted: const Color(0xFF64748B),
    textInverted: const Color(0xFFFFFFFF),
    inputBackground: const Color(0xFFFFFFFF),
    inputBorder: const Color(0xFFD7DCE5),
    surfaceHover: const Color(0xFFF3F5F9),
    error: const Color(0xFFEF4444),
    success: const Color(0xFF16A34A),
    warning: const Color(0xFFB45309),
  );

  static WallosPalette dark(WallosAccentColors accentColors) => WallosPalette(
    main: accentColors.main,
    accent: accentColors.accent,
    hover: accentColors.hover,
    background: const Color(0xFF0F1218),
    headerBackground: const Color(0xFF12151C),
    boxBackground: const Color(0xFF171B23),
    boxBorder: const Color(0xFF262C38),
    text: const Color(0xFFE4E8F1),
    textMuted: const Color(0xFF8B94A7),
    textInverted: const Color(0xFFFFFFFF),
    inputBackground: const Color(0xFF1F2530),
    inputBorder: const Color(0xFF38404F),
    surfaceHover: const Color(0xFF1F2530),
    error: const Color(0xFFEF4444),
    success: const Color(0xFF16A34A),
    warning: const Color(0xFFF59E0B),
  );

  @override
  WallosPalette copyWith({
    Color? main,
    Color? accent,
    Color? hover,
    Color? background,
    Color? headerBackground,
    Color? boxBackground,
    Color? boxBorder,
    Color? text,
    Color? textMuted,
    Color? textInverted,
    Color? inputBackground,
    Color? inputBorder,
    Color? surfaceHover,
    Color? error,
    Color? success,
    Color? warning,
  }) {
    return WallosPalette(
      main: main ?? this.main,
      accent: accent ?? this.accent,
      hover: hover ?? this.hover,
      background: background ?? this.background,
      headerBackground: headerBackground ?? this.headerBackground,
      boxBackground: boxBackground ?? this.boxBackground,
      boxBorder: boxBorder ?? this.boxBorder,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      textInverted: textInverted ?? this.textInverted,
      inputBackground: inputBackground ?? this.inputBackground,
      inputBorder: inputBorder ?? this.inputBorder,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      error: error ?? this.error,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  WallosPalette lerp(ThemeExtension<WallosPalette>? other, double t) {
    if (other is! WallosPalette) return this;
    return WallosPalette(
      main: Color.lerp(main, other.main, t) ?? main,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      hover: Color.lerp(hover, other.hover, t) ?? hover,
      background: Color.lerp(background, other.background, t) ?? background,
      headerBackground:
          Color.lerp(headerBackground, other.headerBackground, t) ??
          headerBackground,
      boxBackground:
          Color.lerp(boxBackground, other.boxBackground, t) ?? boxBackground,
      boxBorder: Color.lerp(boxBorder, other.boxBorder, t) ?? boxBorder,
      text: Color.lerp(text, other.text, t) ?? text,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      textInverted:
          Color.lerp(textInverted, other.textInverted, t) ?? textInverted,
      inputBackground:
          Color.lerp(inputBackground, other.inputBackground, t) ??
          inputBackground,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t) ?? inputBorder,
      surfaceHover:
          Color.lerp(surfaceHover, other.surfaceHover, t) ?? surfaceHover,
      error: Color.lerp(error, other.error, t) ?? error,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
    );
  }
}

extension WallosThemeContext on BuildContext {
  WallosPalette get wallos =>
      Theme.of(this).extension<WallosPalette>() ??
      WallosPalette.light(WallosAccentColors.blue);
}

ThemeData buildWallosTheme({
  required Brightness brightness,
  required String colorTheme,
  WallosCustomColors? customColors,
}) {
  final accents = WallosAccentColors.resolve(colorTheme, custom: customColors);
  final palette = brightness == Brightness.dark
      ? WallosPalette.dark(accents)
      : WallosPalette.light(accents);

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: palette.main,
    onPrimary: palette.main.computeLuminance() > 0.6
        ? const Color(0xFF1C2434)
        : palette.textInverted,
    secondary: palette.accent,
    onSecondary: const Color(0xFF1C2434),
    error: palette.error,
    onError: palette.textInverted,
    surface: palette.boxBackground,
    onSurface: palette.text,
    surfaceContainerHighest: palette.surfaceHover,
    outline: palette.boxBorder,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: palette.background,
    extensions: <ThemeExtension<dynamic>>[palette],
    dividerColor: palette.boxBorder,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.headerBackground,
      foregroundColor: palette.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: palette.boxBackground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.boxBorder),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.boxBackground,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.boxBorder),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.boxBackground,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: TextStyle(color: palette.textMuted, fontSize: 14),
      labelStyle: TextStyle(color: palette.textMuted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.main, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.error),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.main,
        foregroundColor: colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.text,
        backgroundColor: palette.boxBackground,
        side: BorderSide(color: palette.inputBorder),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.headerBackground,
      surfaceTintColor: Colors.transparent,
      indicatorColor: palette.main.withValues(alpha: 0.14),
      iconTheme: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: palette.main, size: 22);
        }
        return IconThemeData(color: palette.textMuted, size: 22);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((
        Set<WidgetState> states,
      ) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            color: palette.main,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          );
        }
        return TextStyle(
          color: palette.textMuted,
          fontWeight: FontWeight.w500,
          fontSize: 11,
        );
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.selected)) return palette.textInverted;
        return palette.textMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.selected)) return palette.main;
        return palette.surfaceHover;
      }),
      trackOutlineColor: WidgetStateProperty.all(palette.inputBorder),
    ),
    textTheme: ThemeData(
      brightness: brightness,
    ).textTheme.apply(bodyColor: palette.text, displayColor: palette.text),
  );
}
