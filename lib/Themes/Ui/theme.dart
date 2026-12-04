import "package:flutter/material.dart";

/// Font families used by the app.
class AppFonts {
  static const String persian = "Vazir";   // Pashto + Persian + Arabic
  static const String latin   = "Inter";   // English (and any other LTR Latin locale)

  /// Returns the font family that should be used for [locale].
  ///
  /// English → Inter (Latin, tighter metrics)
  /// fa / ps / ar → Vazir (Persian / Pashto script)
  static String forLocale(Locale? locale) {
    final code = (locale?.languageCode ?? "en").toLowerCase();
    switch (code) {
      case "fa":
      case "ps":
      case "ar":
        return persian;
      default:
        return latin;
    }
  }
}

class AppThemes {
  final TextTheme textTheme;

  /// The active locale, injected from `LocalizationBloc`.
  final Locale? locale;

  const AppThemes(this.textTheme, {this.locale});

  /// Font family resolved once per construction.
  String get _fontFamily => AppFonts.forLocale(locale);

  // ---------------------------------------------------------------------------
  // LIGHT  (unchanged from your original)
  // ---------------------------------------------------------------------------
  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff005994),
      surfaceTint: Color(0xff005994),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xffd6e8ff),
      onPrimaryContainer: Color(0xff001c33),
      primaryFixed: Color(0xffd6e8ff),
      primaryFixedDim: Color(0xffa9ccff),
      onPrimaryFixed: Color(0xff001c33),
      onPrimaryFixedVariant: Color(0xff00457a),

      secondary: Color(0xff4a5c7c),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xffdce5f5),
      onSecondaryContainer: Color(0xff0d1c33),
      secondaryFixed: Color(0xffdce5f5),
      secondaryFixedDim: Color(0xffbcc8dc),
      onSecondaryFixed: Color(0xff0d1c33),
      onSecondaryFixedVariant: Color(0xff33445c),

      tertiary: Color(0xff7c4d80),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xfff7e1f9),
      onTertiaryContainer: Color(0xff2d1330),
      tertiaryFixed: Color(0xfff7e1f9),
      tertiaryFixedDim: Color(0xffd9c1dc),
      onTertiaryFixed: Color(0xff2d1330),
      onTertiaryFixedVariant: Color(0xff614265),

      error: Color(0xffba1a1a),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffffdad6),
      onErrorContainer: Color(0xff410002),

      surface: Color(0xFFf9f9fd),
      onSurface: Color(0xff1a1b1f),
      surfaceDim: Color(0xffdad9de),
      surfaceBright: Color(0xfff9f9fd),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff3f3f7),
      surfaceContainer: Color(0xffededf1),
      surfaceContainerHigh: Color(0xffe7e8ec),
      surfaceContainerHighest: Color(0xffe1e2e6),
      onSurfaceVariant: Color(0xff43474e),

      outline: Color(0xff73777f),
      outlineVariant: Color(0xffc3c7d0),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff2f3033),
      onInverseSurface: Color(0xfff1f0f4),
      inversePrimary: Color(0xffa9ccff),
    );
  }

  // ---------------------------------------------------------------------------
  // DARK  (reworked: coherent tonal ladder, M3‑compliant contrast)
  // ---------------------------------------------------------------------------
  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      // Primary – vibrant but readable on dark surfaces
      primary: Color(0xff9ccaff),
      surfaceTint: Color(0xff9ccaff),
      onPrimary: Color(0xff003258),
      primaryContainer: Color(0xff00497d),
      onPrimaryContainer: Color(0xffd6e8ff),
      primaryFixed: Color(0xffd6e8ff),
      primaryFixedDim: Color(0xff9ccaff),
      onPrimaryFixed: Color(0xff001c33),
      onPrimaryFixedVariant: Color(0xff00497d),

      // Secondary – muted blue‑grey
      secondary: Color(0xffb8c8e4),
      onSecondary: Color(0xff22314a),
      secondaryContainer: Color(0xff3a4963),
      onSecondaryContainer: Color(0xffd4e2f8),
      secondaryFixed: Color(0xffd4e2f8),
      secondaryFixedDim: Color(0xffb8c8e4),
      onSecondaryFixed: Color(0xff0d1c33),
      onSecondaryFixedVariant: Color(0xff3a4963),

      // Tertiary – balanced purple
      tertiary: Color(0xffe5b8e9),
      onTertiary: Color(0xff452a49),
      tertiaryContainer: Color(0xff5d4161),
      onTertiaryContainer: Color(0xfffbd7fd),
      tertiaryFixed: Color(0xfffbd7fd),
      tertiaryFixedDim: Color(0xffe5b8e9),
      onTertiaryFixed: Color(0xff2d1330),
      onTertiaryFixedVariant: Color(0xff5d4161),

      // Error – visible but not neon
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),

      // ── Surfaces ──────────────────────────────────────────────────────────
      // Lowest → highest, each step is a small, predictable lightness bump.
      // No pure black; base sits at ~#121418 so containers read as "raised".
      surface: Color(0xff121418),
      onSurface: Color(0xffe3e2e6),
      surfaceDim: Color(0xff121418),
      surfaceBright: Color(0xff383a3f),

      surfaceContainerLowest: Color(0xff0d0e11),
      surfaceContainerLow: Color(0xff1a1b1f),
      surfaceContainer: Color(0xff1e1f23),
      surfaceContainerHigh: Color(0xff292a2e),
      surfaceContainerHighest: Color(0xff343539),

      onSurfaceVariant: Color(0xffc3c6cf),

      outline: Color(0xff8d9099),
      outlineVariant: Color(0xff44474e),

      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffe3e2e6),
      onInverseSurface: Color(0xff2f3033),
      inversePrimary: Color(0xff005994),
    );
  }

  ThemeData light() => theme(lightScheme(), true);
  ThemeData dark() => theme(darkScheme(), false);

  ThemeData theme(ColorScheme colorScheme, bool isLight) {
    // Cards / dialogs / sheets pull from the container ladder so hierarchy
    // is consistent between light and dark.
    final surfaceElevated = isLight
        ? colorScheme.surfaceContainerLow
        : colorScheme.surfaceContainer;

    return ThemeData(
      useMaterial3: true,
      fontFamily: _fontFamily,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,

      scaffoldBackgroundColor: colorScheme.surface,
      canvasColor: colorScheme.surface,
      dividerColor: colorScheme.outlineVariant,

      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: isLight ? 1 : 0,
        scrolledUnderElevation: isLight ? 2 : 1,
        shadowColor: colorScheme.shadow.withValues(alpha: 0.12),
        surfaceTintColor: isLight
            ? colorScheme.surface
            : colorScheme.surfaceTint.withValues(alpha: 0.05),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontFamily: _fontFamily,
          color: colorScheme.onSurface,
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
      ),

      dialogTheme: DialogThemeData(
        elevation: 0,
        backgroundColor: surfaceElevated,
        surfaceTintColor: colorScheme.surfaceTint,
        barrierColor: colorScheme.scrim.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontFamily: _fontFamily,
          color: colorScheme.onSurface,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          fontFamily: _fontFamily,
          color: colorScheme.onSurfaceVariant,
        ),
      ),

      cardTheme: CardThemeData(
        color: surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: isLight ? 1 : 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      textTheme: textTheme.apply(
        fontFamily: _fontFamily,
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),

      iconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: isLight ? 2 : 0,
          shadowColor: colorScheme.shadow.withValues(alpha: 0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        selectedColor: colorScheme.primaryContainer,
        disabledColor: colorScheme.surfaceContainerLow,
        labelStyle: TextStyle(
          fontFamily: _fontFamily,
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: _fontFamily,
          color: colorScheme.onPrimaryContainer,
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),

      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        iconColor: colorScheme.onSurfaceVariant,
        textColor: colorScheme.onSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 0.5,
        space: 8,
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        elevation: isLight ? 4 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceElevated,
        surfaceTintColor: colorScheme.surfaceTint,
        modalBackgroundColor: surfaceElevated,
        modalBarrierColor: colorScheme.scrim.withValues(alpha: 0.4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        elevation: isLight ? 2 : 0,
        indicatorColor: colorScheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
            fontFamily: _fontFamily,
            color: states.contains(WidgetState.selected)
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
              (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.onPrimaryContainer),
        unselectedIconTheme:
        IconThemeData(color: colorScheme.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(
          fontFamily: _fontFamily,
          color: colorScheme.onPrimaryContainer,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: _fontFamily,
          color: colorScheme.onSurfaceVariant,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: _fontFamily,
          color: colorScheme.onInverseSurface,
        ),
        actionTextColor: colorScheme.inversePrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        circularTrackColor: colorScheme.surfaceContainerHighest,
        linearTrackColor: colorScheme.surfaceContainerHighest,
      ),

      // NOTE: no `inputDecorationTheme` here on purpose.
      // Text fields keep their original look (no added fill / shape / colors).
    );
  }

  List<ExtendedColor> get extendedColors => [];
}

class ExtendedColor {
  final Color seed, value;
  final ColorFamily light;
  final ColorFamily lightHighContrast;
  final ColorFamily lightMediumContrast;
  final ColorFamily dark;
  final ColorFamily darkHighContrast;
  final ColorFamily darkMediumContrast;

  const ExtendedColor({
    required this.seed,
    required this.value,
    required this.light,
    required this.lightHighContrast,
    required this.lightMediumContrast,
    required this.dark,
    required this.darkHighContrast,
    required this.darkMediumContrast,
  });
}

class ColorFamily {
  const ColorFamily({
    required this.color,
    required this.onColor,
    required this.colorContainer,
    required this.onColorContainer,
  });

  final Color color;
  final Color onColor;
  final Color colorContainer;
  final Color onColorContainer;
}