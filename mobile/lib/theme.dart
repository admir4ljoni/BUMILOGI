// The website's design tokens (web/app/globals.css), so the app looks like the same product.
// White base, brand colors as accents, ink text on brand colors, colored text in the -deep shades.
import 'package:material_ui/material_ui.dart';

class AppColors {
  static const orange = Color(0xFFF29544); // the primary action
  static const orangePressed = Color(0xFFE8833A);
  static const pink = Color(0xFFF280AA);
  static const purple = Color(0xFFCF82D9);
  static const green = Color(0xFFCAD95B);
  static const yellow = Color(0xFFF2CD5E);
  static const blue = Color(0xFF7CC4EC); // Set Samudra

  static const orangeDeep = Color(0xFFA8521A);
  static const pinkDeep = Color(0xFFB23A68);
  static const purpleDeep = Color(0xFF8A3E96);
  static const greenDeep = Color(0xFF5E6B12);
  static const yellowDeep = Color(0xFF8A6608);
  static const blueDeep = Color(0xFF1F6A96);

  static const white = Color(0xFFFFFFFF);
  static const cream = Color(0xFFF5EFE6); // board cells, soft panels
  static const sand = Color(0xFFE8DFD3); // neutral badges, skeletons
  static const rock = Color(0xFFB39674); // obstacles
  static const line = Color(0xFFE3DBD0); // borders, dividers
  static const ink = Color(0xFF2B2622); // text, edges, shadows
  static const inkMuted = Color(0xFF6B6158);
}

// An edition's `color` from the API is a token name, like the web's var(--${color}).
const _editionColors = {
  'orange': AppColors.orange,
  'pink': AppColors.pink,
  'purple': AppColors.purple,
  'green': AppColors.green,
  'yellow': AppColors.yellow,
  'blue': AppColors.blue,
};

Color editionColor(String token) => _editionColors[token] ?? AppColors.orange;

// A brand color mixed into white, like the web's color-mix(... 35%, white): soft panels with ink text.
Color tint(Color color) => Color.lerp(AppColors.white, color, 0.35)!;

// Classrooms take turns through the palette by id, so each keeps its color.
const _classroomColors = [AppColors.yellow, AppColors.green, AppColors.blue, AppColors.pink, AppColors.purple];
Color classroomColor(int id) => _classroomColors[id % _classroomColors.length];

class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 40.0;
  static const screen = 20.0; // screen padding
}

class Radii {
  static const tile = 14.0; // arrow tiles
  static const input = 16.0; // inputs and toasts
  static const card = 28.0; // cards and the board frame
}

// Touchable things look like printed pieces: an ink edge and a hard (unblurred) shadow below.
class Lift {
  static const edgeWidth = 2.5;
  static const shadowOffset = 4.0;
  static const pressDuration = Duration(milliseconds: 120);
  static const pressCurve = Cubic(0.22, 1, 0.36, 1);
}

class AppText {
  static const title = TextStyle(
    fontFamily: 'Unbounded',
    fontWeight: FontWeight.w700,
    fontSize: 26,
    height: 1.15,
    letterSpacing: -0.5,
    color: AppColors.ink,
  );
  static const cardTitle = TextStyle(
    fontFamily: 'Unbounded',
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 1.25,
    color: AppColors.ink,
  );
  static const body = TextStyle(
    fontFamily: 'Lexend',
    fontWeight: FontWeight.w400,
    fontSize: 17,
    height: 1.5,
    color: AppColors.ink,
  );
  static const muted = TextStyle(
    fontFamily: 'Lexend',
    fontWeight: FontWeight.w400,
    fontSize: 15,
    height: 1.5,
    color: AppColors.inkMuted,
  );
  static const label = TextStyle(
    fontFamily: 'Lexend',
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 1.3,
    color: AppColors.ink,
  );
}

OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(Radii.input),
  borderSide: BorderSide(color: color, width: 2),
);

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Lexend',
    scaffoldBackgroundColor: AppColors.white,
    colorScheme: const ColorScheme.light(
      primary: AppColors.orange,
      onPrimary: AppColors.ink,
      secondary: AppColors.purple,
      onSecondary: AppColors.ink,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      outline: AppColors.line,
      error: AppColors.pinkDeep,
    ),
    textTheme: const TextTheme(
      headlineMedium: AppText.title,
      titleLarge: AppText.cardTitle,
      titleMedium: AppText.label,
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
      bodySmall: AppText.muted,
      labelLarge: AppText.label,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Unbounded',
        fontWeight: FontWeight.w700,
        fontSize: 20,
        letterSpacing: -0.3,
        color: AppColors.ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      labelStyle: AppText.label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintStyle: AppText.body.copyWith(color: AppColors.inkMuted),
      helperStyle: AppText.muted,
      errorStyle: AppText.muted.copyWith(color: AppColors.pinkDeep),
      helperMaxLines: 2,
      errorMaxLines: 2,
      border: _inputBorder(AppColors.line),
      enabledBorder: _inputBorder(AppColors.line),
      focusedBorder: _inputBorder(AppColors.purpleDeep),
      errorBorder: _inputBorder(AppColors.pinkDeep),
      focusedErrorBorder: _inputBorder(AppColors.pinkDeep),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.ink,
      selectionColor: AppColors.purple,
      selectionHandleColor: AppColors.purpleDeep,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.orangeDeep,
        textStyle: AppText.label,
        minimumSize: const Size(48, 48),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.orange,
      linearTrackColor: AppColors.cream,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 2),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.ink,
      unselectedLabelColor: AppColors.inkMuted,
      labelStyle: AppText.label,
      unselectedLabelStyle: AppText.label,
      indicatorColor: AppColors.orange,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: const UnderlineTabIndicator(borderSide: BorderSide(color: AppColors.orange, width: 4)),
      dividerColor: AppColors.line,
    ),
    // The bottom bar: flat white, the current tab in a yellow pill with an ink edge.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: AppColors.yellow,
      indicatorShape: const StadiumBorder(side: BorderSide(color: AppColors.ink, width: 2)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => AppText.label.copyWith(
          fontSize: 13,
          color: states.contains(WidgetState.selected) ? AppColors.ink : AppColors.inkMuted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: states.contains(WidgetState.selected) ? AppColors.ink : AppColors.inkMuted),
      ),
    ),
    // Toasts: ink text on sand, radius 16.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.sand,
      contentTextStyle: AppText.body.copyWith(fontSize: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.input)),
      elevation: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: AppColors.line,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card))),
    ),
    dialogTheme: DialogThemeData(
      elevation: 0,
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: AppText.cardTitle,
      contentTextStyle: AppText.body,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card)),
    ),
    // No blurred shadows anywhere: the line border sets the menu and dialog apart.
    popupMenuTheme: PopupMenuThemeData(
      elevation: 0,
      color: AppColors.white,
      surfaceTintColor: Colors.transparent,
      textStyle: AppText.body,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.input),
        side: const BorderSide(color: AppColors.line, width: 2),
      ),
    ),
  );
}
