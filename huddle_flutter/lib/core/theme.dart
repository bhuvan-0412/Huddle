import 'package:google_fonts/google_fonts.dart';

import 'material.dart';

/// Deep green on pale lilac: light enough to read in full sun, with dark
/// buttons that stand out from everything else.
abstract final class HuddleColors {
  static const lilac = Color(0xFFD7C3FF);
  static const ink = Color(0xFF12382B);
  static const muted = Color(0xFF466055);
  static const line = Color(0xFFD5CAEC);
  static const ground = Color(0xFFF7F3FF);
  static const panel = Color(0xFFEBE3FB);
  static const edge = Color(0xFF6E8A7C);
  static const red = Color(0xFFB3261E);
}

/// Mukta covers Latin and Devanagari. Telugu names and messages use Anek
/// Telugu beside it.
TextStyle _mukta(TextStyle? base) => GoogleFonts.mukta(
  textStyle: base,
).copyWith(fontFamilyFallback: [GoogleFonts.anekTelugu().fontFamily!]);

ThemeData huddleTheme() {
  const scheme = ColorScheme.light(
    primary: HuddleColors.ink,
    onPrimary: Colors.white,
    secondary: HuddleColors.lilac,
    onSecondary: HuddleColors.ink,
    surface: HuddleColors.ground,
    onSurface: HuddleColors.ink,
    onSurfaceVariant: HuddleColors.muted,
    surfaceContainerHighest: HuddleColors.panel,
    outline: HuddleColors.edge,
    outlineVariant: HuddleColors.line,
    error: HuddleColors.red,
  );
  final base = ThemeData(colorScheme: scheme);
  TextStyle style(double size, FontWeight weight, {double height = 1.35}) =>
      _mukta(
        TextStyle(
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: 0,
          color: HuddleColors.ink,
        ),
      );
  final text = base.textTheme.copyWith(
    displaySmall: style(40, FontWeight.w700, height: 1.1),
    headlineMedium: style(28, FontWeight.w700, height: 1.15),
    titleLarge: style(22, FontWeight.w700, height: 1.2),
    titleMedium: style(18, FontWeight.w600, height: 1.25),
    bodyLarge: style(17, FontWeight.w400),
    bodyMedium: style(16, FontWeight.w400),
    bodySmall: style(
      14.5,
      FontWeight.w400,
    ).copyWith(color: HuddleColors.muted),
    labelLarge: style(17, FontWeight.w600, height: 1.2),
    labelMedium: style(15, FontWeight.w600, height: 1.2),
  );
  const shape = StadiumBorder();
  const size = Size(64, 56);
  final choice = WidgetStateColor.resolveWith(
    (s) => s.contains(WidgetState.selected) ? Colors.white : HuddleColors.ink,
  );
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: HuddleColors.ground,
    iconTheme: const IconThemeData(color: HuddleColors.ink),
    hoverColor: HuddleColors.ink.withValues(alpha: 0.05),
    appBarTheme: AppBarTheme(
      backgroundColor: HuddleColors.ground,
      foregroundColor: HuddleColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: text.titleLarge,
      titleSpacing: 20,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        disabledBackgroundColor: HuddleColors.line,
        disabledForegroundColor: HuddleColors.muted,
        minimumSize: size,
        shape: shape,
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        shape: shape,
        foregroundColor: HuddleColors.ink,
        side: const BorderSide(color: HuddleColors.ink, width: 2),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: HuddleColors.ink,
        minimumSize: const Size(48, 48),
        shape: shape,
        textStyle: text.labelMedium,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: HuddleColors.ink,
      side: const BorderSide(color: HuddleColors.edge),
      labelStyle: text.labelMedium?.copyWith(color: choice),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      shape: shape,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.white,
        selectedBackgroundColor: HuddleColors.ink,
        selectedForegroundColor: Colors.white,
        foregroundColor: HuddleColors.ink,
        minimumSize: const Size(48, 48),
        side: const BorderSide(color: HuddleColors.edge),
        textStyle: text.labelMedium,
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hoverColor: Colors.transparent,
      labelStyle: text.bodyMedium,
      hintStyle: text.bodyMedium?.copyWith(color: HuddleColors.muted),
      helperStyle: text.bodySmall,
      helperMaxLines: 3,
      errorMaxLines: 3,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        borderSide: BorderSide(color: HuddleColors.edge),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        borderSide: BorderSide(color: HuddleColors.edge),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        borderSide: BorderSide(color: HuddleColors.ink, width: 2),
      ),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: HuddleColors.ink,
      thumbColor: HuddleColors.ink,
      inactiveTrackColor: HuddleColors.line,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: HuddleColors.ink,
      selectionColor: HuddleColors.lilac,
      selectionHandleColor: HuddleColors.ink,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: HuddleColors.ink,
    ),
    dividerTheme: const DividerThemeData(
      color: HuddleColors.line,
      space: 1,
      thickness: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: HuddleColors.lilac,
      height: 68,
      iconTheme: const WidgetStatePropertyAll(
        IconThemeData(color: HuddleColors.ink),
      ),
      labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      constraints: BoxConstraints(maxWidth: 560),
    ),
    dialogTheme: DialogThemeData(titleTextStyle: text.titleLarge),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: HuddleColors.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
  );
}

/// The colour a whole party shares at Meet, filling the screen only while
/// someone holds their phone up. It is always named on screen
/// too, so it works without telling colours apart.
typedef GoColor = ({String name, Color color, Color on});

const goPalette = <GoColor>[
  (name: 'Red', color: Color(0xFFC8102E), on: Colors.white),
  (name: 'Orange', color: Color(0xFFFF8A00), on: HuddleColors.ink),
  (name: 'Yellow', color: Color(0xFFFFD60A), on: HuddleColors.ink),
  (name: 'Green', color: Color(0xFF08703A), on: Colors.white),
  (name: 'Sky', color: Color(0xFF35D0F2), on: HuddleColors.ink),
  (name: 'Blue', color: Color(0xFF1D4ED8), on: Colors.white),
  (name: 'Purple', color: Color(0xFF6D28D9), on: Colors.white),
  (name: 'Pink', color: Color(0xFFFF7AB8), on: HuddleColors.ink),
];
