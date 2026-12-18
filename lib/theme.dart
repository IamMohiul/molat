import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The Cloth-bound Library palette: walnut shelves, bookcloth spines, gold foil.
abstract final class Shelf {
  static const walnut = Color(0xFF2A1D17);
  static const walnutDeep = Color(0xFF1F1510);
  static const walnutRaised = Color(0xFF35261E);
  static const board = Color(0xFF4A3326);
  static const boardLip = Color(0xFF6A4A36);
  static const foil = Color(0xFFC9A14A);
  static const foilBright = Color(0xFFE2BE6A);
  static const foilDim = Color(0xFF8E7240);
  static const parchment = Color(0xFFEFE6D4);
  static const parchmentDim = Color(0xFFBFAE92);
  static const rule = Color(0xFF5A4335);
  static const danger = Color(0xFFE07A5F);

  /// Bookcloth spine colours. A book keeps the same colour for life.
  static const cloth = <Color>[
    Color(0xFF6E1F2A), // maroon
    Color(0xFF1F4A3A), // bottle green
    Color(0xFF23335C), // navy
    Color(0xFF5B3A1F), // tobacco
    Color(0xFF3D2A4A), // aubergine
    Color(0xFF24464F), // slate teal
    Color(0xFF5A1A1A), // oxblood
    Color(0xFF584518), // ochre cloth (darkened so bright foil reaches 5.2:1)
  ];
}

TextStyle foilSerif({double size = 18, Color color = Shelf.foil, FontWeight? weight}) =>
    GoogleFonts.tiroBangla(fontSize: size, color: color, fontWeight: weight, height: 1.2);

ThemeData buildTheme() {
  final scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Shelf.foil,
    onPrimary: Shelf.walnutDeep,
    primaryContainer: const Color(0xFF4E3B1C),
    onPrimaryContainer: Shelf.foilBright,
    secondary: Shelf.parchmentDim,
    onSecondary: Shelf.walnutDeep,
    secondaryContainer: Shelf.walnutRaised,
    onSecondaryContainer: Shelf.parchment,
    surface: Shelf.walnut,
    onSurface: Shelf.parchment,
    onSurfaceVariant: Shelf.parchmentDim,
    surfaceContainerLowest: Shelf.walnutDeep,
    surfaceContainerLow: const Color(0xFF261A14),
    surfaceContainer: Shelf.walnutRaised,
    surfaceContainerHigh: const Color(0xFF3B2B22),
    surfaceContainerHighest: const Color(0xFF443228),
    outline: Shelf.rule,
    outlineVariant: const Color(0xFF443228),
    error: Shelf.danger,
    onError: Shelf.walnutDeep,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true, brightness: Brightness.dark);
  final text = GoogleFonts.hindSiliguriTextTheme(base.textTheme).apply(
    bodyColor: Shelf.parchment,
    displayColor: Shelf.parchment,
  );
  return base.copyWith(
    scaffoldBackgroundColor: Shelf.walnut,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: Shelf.walnutDeep,
      foregroundColor: Shelf.parchment,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: foilSerif(size: 24),
    ),
    drawerTheme: const DrawerThemeData(backgroundColor: Shelf.walnutDeep),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      selectedColor: Shelf.foil,
      side: const BorderSide(color: Shelf.rule),
      // Hind Siliguri's tall line box pushes chip labels down; set the line height explicitly.
      labelStyle: text.labelLarge?.copyWith(
        height: 1.25,
        color: WidgetStateColor.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Shelf.walnutDeep : Shelf.parchmentDim,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      checkmarkColor: Shelf.walnutDeep,
      shape: const StadiumBorder(),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Shelf.foil,
      foregroundColor: Shelf.walnutDeep,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Shelf.walnutRaised,
      showDragHandle: true,
      dragHandleColor: Shelf.rule,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Shelf.walnutDeep,
      labelStyle: const TextStyle(color: Shelf.parchmentDim),
      floatingLabelStyle: const TextStyle(color: Shelf.foil),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Shelf.rule),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Shelf.foil, width: 1.5),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Shelf.parchment,
      contentTextStyle: TextStyle(color: Shelf.walnutDeep),
      actionTextColor: Color(0xFF6E1F2A),
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(color: Shelf.rule, thickness: 1, space: 1),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Shelf.foil,
      selectionColor: Color(0x66C9A14A),
      selectionHandleColor: Shelf.foil,
    ),
  );
}
