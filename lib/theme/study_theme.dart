import 'package:material_ui/material_ui.dart';

const studySeed = Color(0xff087f80);

ThemeData buildStudyTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: studySeed,
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xff67d8ca) : studySeed,
        onPrimary: dark ? const Color(0xff003b37) : Colors.white,
        surface: dark ? const Color(0xff202d32) : Colors.white,
        onSurface: dark ? const Color(0xffe0eeee) : const Color(0xff182d3b),
        onSurfaceVariant: dark
            ? const Color(0xffa9bfc4)
            : const Color(0xff526775),
        surfaceContainerHighest: dark
            ? const Color(0xff2a3b41)
            : const Color(0xffedf2f1),
        outlineVariant: dark
            ? const Color(0xff384b51)
            : const Color(0xffdce5e3),
      );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xff141e23)
        : const Color(0xfff3f6f5),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surface,
      indicatorColor: dark ? const Color(0xff24534e) : const Color(0xffd4eeea),
      height: 70,
    ),
  );
}
