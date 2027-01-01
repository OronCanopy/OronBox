import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:oronbox/src/app/router/app_page_transitions.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.info,
    required this.healthHeartRate,
    required this.healthRestingHeartRate,
    required this.healthBloodOxygen,
    required this.healthStress,
    required this.healthVitality,
    required this.healthSleep,
    required this.healthActiveCalories,
    required this.healthSteps,
    required this.healthStanding,
    required this.healthHrv,
    required this.healthWristTemperature,
    required this.healthSunlight,
    required this.healthRespiration,
    required this.healthPace,
    required this.healthPower,
    required this.sleepAwake,
    required this.sleepRem,
    required this.sleepLight,
    required this.sleepDeep,
  });

  final Color success;
  final Color warning;
  final Color info;
  // Every health metric owns one accent; keep them distinguishable from each
  // other in both brightnesses when adding or changing one.
  final Color healthHeartRate;
  final Color healthRestingHeartRate;
  final Color healthBloodOxygen;
  final Color healthStress;
  final Color healthVitality;
  final Color healthSleep;
  final Color healthActiveCalories;
  final Color healthSteps;
  final Color healthStanding;
  final Color healthHrv;
  final Color healthWristTemperature;
  final Color healthSunlight;
  final Color healthRespiration;
  final Color healthPace;
  final Color healthPower;
  final Color sleepAwake;
  final Color sleepRem;
  final Color sleepLight;
  final Color sleepDeep;

  static AppSemanticColors defaults(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return AppSemanticColors(
      success: dark ? const Color(0xFF8BD49A) : const Color(0xFF2E7D32),
      warning: dark ? const Color(0xFFFFCC80) : const Color(0xFFB26A00),
      info: dark ? const Color(0xFF90CAF9) : const Color(0xFF1565C0),
      healthHeartRate: dark ? const Color(0xFFFF6B6B) : const Color(0xFFD32F2F),
      healthRestingHeartRate: dark
          ? const Color(0xFFFDAAD3)
          : const Color(0xFFA11173),
      healthBloodOxygen: dark
          ? const Color(0xFF8EBFFE)
          : const Color(0xFF0872EC),
      healthStress: dark ? const Color(0xFF24FFC0) : const Color(0xFF008C66),
      healthVitality: dark ? const Color(0xFFE1A51C) : const Color(0xFFDB9C1F),
      healthSleep: dark ? const Color(0xFFB79BFF) : const Color(0xFF6A3FC4),
      healthActiveCalories: dark
          ? const Color(0xFFE67502)
          : const Color(0xFFF96705),
      healthSteps: dark ? const Color(0xFF29D765) : const Color(0xFF34AB1E),
      healthStanding: dark ? const Color(0xFF4EE3FE) : const Color(0xFF03678F),
      healthHrv: dark ? const Color(0xFFE360D4) : const Color(0xFFCA4DC1),
      healthWristTemperature: dark
          ? const Color(0xFFF9C484)
          : const Color(0xFF8C411B),
      healthSunlight: dark ? const Color(0xFFEDE127) : const Color(0xFF8A7A00),
      healthRespiration: dark
          ? const Color(0xFF19B3BA)
          : const Color(0xFF02A3BE),
      healthPace: dark ? const Color(0xFF8DAB60) : const Color(0xFF48630A),
      healthPower: dark ? const Color(0xFF748FFD) : const Color(0xFF8A8AEF),
      sleepAwake: const Color(0xFFB8C1D5),
      sleepRem: const Color(0xFF47BEFF),
      sleepLight: const Color(0xFF3986F6),
      sleepDeep: const Color(0xFF2231B6),
    );
  }

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? warning,
    Color? info,
    Color? healthHeartRate,
    Color? healthRestingHeartRate,
    Color? healthBloodOxygen,
    Color? healthStress,
    Color? healthVitality,
    Color? healthSleep,
    Color? healthActiveCalories,
    Color? healthSteps,
    Color? healthStanding,
    Color? healthHrv,
    Color? healthWristTemperature,
    Color? healthSunlight,
    Color? healthRespiration,
    Color? healthPace,
    Color? healthPower,
    Color? sleepAwake,
    Color? sleepRem,
    Color? sleepLight,
    Color? sleepDeep,
  }) => AppSemanticColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    info: info ?? this.info,
    healthHeartRate: healthHeartRate ?? this.healthHeartRate,
    healthRestingHeartRate:
        healthRestingHeartRate ?? this.healthRestingHeartRate,
    healthBloodOxygen: healthBloodOxygen ?? this.healthBloodOxygen,
    healthStress: healthStress ?? this.healthStress,
    healthVitality: healthVitality ?? this.healthVitality,
    healthSleep: healthSleep ?? this.healthSleep,
    healthActiveCalories: healthActiveCalories ?? this.healthActiveCalories,
    healthSteps: healthSteps ?? this.healthSteps,
    healthStanding: healthStanding ?? this.healthStanding,
    healthHrv: healthHrv ?? this.healthHrv,
    healthWristTemperature:
        healthWristTemperature ?? this.healthWristTemperature,
    healthSunlight: healthSunlight ?? this.healthSunlight,
    healthRespiration: healthRespiration ?? this.healthRespiration,
    healthPace: healthPace ?? this.healthPace,
    healthPower: healthPower ?? this.healthPower,
    sleepAwake: sleepAwake ?? this.sleepAwake,
    sleepRem: sleepRem ?? this.sleepRem,
    sleepLight: sleepLight ?? this.sleepLight,
    sleepDeep: sleepDeep ?? this.sleepDeep,
  );

  @override
  AppSemanticColors lerp(covariant AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      healthHeartRate: Color.lerp(healthHeartRate, other.healthHeartRate, t)!,
      healthRestingHeartRate: Color.lerp(
        healthRestingHeartRate,
        other.healthRestingHeartRate,
        t,
      )!,
      healthBloodOxygen: Color.lerp(
        healthBloodOxygen,
        other.healthBloodOxygen,
        t,
      )!,
      healthStress: Color.lerp(healthStress, other.healthStress, t)!,
      healthVitality: Color.lerp(healthVitality, other.healthVitality, t)!,
      healthSleep: Color.lerp(healthSleep, other.healthSleep, t)!,
      healthActiveCalories: Color.lerp(
        healthActiveCalories,
        other.healthActiveCalories,
        t,
      )!,
      healthSteps: Color.lerp(healthSteps, other.healthSteps, t)!,
      healthStanding: Color.lerp(healthStanding, other.healthStanding, t)!,
      healthHrv: Color.lerp(healthHrv, other.healthHrv, t)!,
      healthWristTemperature: Color.lerp(
        healthWristTemperature,
        other.healthWristTemperature,
        t,
      )!,
      healthSunlight: Color.lerp(healthSunlight, other.healthSunlight, t)!,
      healthRespiration: Color.lerp(
        healthRespiration,
        other.healthRespiration,
        t,
      )!,
      healthPace: Color.lerp(healthPace, other.healthPace, t)!,
      healthPower: Color.lerp(healthPower, other.healthPower, t)!,
      sleepAwake: Color.lerp(sleepAwake, other.sleepAwake, t)!,
      sleepRem: Color.lerp(sleepRem, other.sleepRem, t)!,
      sleepLight: Color.lerp(sleepLight, other.sleepLight, t)!,
      sleepDeep: Color.lerp(sleepDeep, other.sleepDeep, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppSemanticColors get appColors =>
      Theme.of(this).extension<AppSemanticColors>() ??
      AppSemanticColors.defaults(Theme.of(this).brightness);

  Color get appSelectionContainer =>
      Theme.of(this).colorScheme.primaryContainer;

  Color get appSelectionForeground =>
      Theme.of(this).colorScheme.onPrimaryContainer;
}

ThemeData oledDarkTheme(ThemeData defaultDarkTheme) {
  return defaultDarkTheme.copyWith(
    scaffoldBackgroundColor: Colors.black,
    colorScheme: defaultDarkTheme.colorScheme.copyWith(
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      surface: Colors.black,
      onSurface: Colors.white,
    ),
  );
}

abstract final class AppTheme {
  static const _windowsFontFallback = <String>[
    'Microsoft YaHei UI',
    'Microsoft YaHei',
    'DengXian',
    'SimSun',
    'Microsoft JhengHei UI',
    'Microsoft JhengHei',
    'Yu Gothic UI',
    'Malgun Gothic',
    'Noto Sans CJK SC',
    'Source Han Sans SC',
  ];

  static final ThemeData light = buildLightTheme();
  static final ThemeData dark = buildDarkTheme();
  static final ThemeData oledDark = oledDarkTheme(dark);

  static const pageTransitionsTheme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: AppSlidePageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
    },
  );

  static Widget buildPlatformPageTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final route = ModalRoute.of(context);
    if (route is! PageRoute<dynamic>) return child;
    final theme = Theme.of(context);
    final builder = theme.pageTransitionsTheme.builders[theme.platform];
    return builder?.buildTransitions(
          route,
          context,
          animation,
          secondaryAnimation,
          child,
        ) ??
        child;
  }

  static ThemeData buildLightTheme({ColorScheme? colorScheme}) {
    return _buildTheme(Brightness.light, colorScheme: colorScheme);
  }

  static ThemeData buildDarkTheme({ColorScheme? colorScheme}) {
    return _buildTheme(Brightness.dark, colorScheme: colorScheme);
  }

  static ThemeData buildOledDarkTheme({ColorScheme? colorScheme}) {
    return oledDarkTheme(buildDarkTheme(colorScheme: colorScheme));
  }

  static ThemeData _buildTheme(
    Brightness brightness, {
    ColorScheme? colorScheme,
  }) {
    final effectiveColorScheme = _withLayeredSurfaces(
      colorScheme ??
          ColorScheme.fromSeed(
            seedColor: const Color(0xFF6750A4),
            brightness: brightness,
          ),
    );
    final typography = Typography.material2025(
      platform: defaultTargetPlatform,
      colorScheme: effectiveColorScheme,
    );
    final fontFamilyFallback = defaultTargetPlatform == TargetPlatform.windows
        ? _windowsFontFallback
        : null;
    // Component themes are not localized by Theme.of, so they need the sizes.
    final textTheme = typography.englishLike
        .merge(
          brightness == Brightness.dark ? typography.white : typography.black,
        )
        .apply(fontFamilyFallback: fontFamilyFallback);

    return ThemeData(
      useMaterial3: true,
      fontFamilyFallback: fontFamilyFallback,
      colorScheme: effectiveColorScheme,
      brightness: brightness,
      typography: typography,
      pageTransitionsTheme: pageTransitionsTheme,
      scaffoldBackgroundColor: effectiveColorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: effectiveColorScheme.surface,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          statusBarIconBrightness: brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
          statusBarBrightness: brightness,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StyleConstants.cardRadius),
        ),
        color: effectiveColorScheme.surfaceBright,
      ),
      chipTheme: ChipThemeData(
        elevation: 0,
        selectedColor: effectiveColorScheme.secondaryContainer,
        backgroundColor: effectiveColorScheme.surfaceBright,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          side: BorderSide.none,
          backgroundColor: effectiveColorScheme.surfaceContainerHigh,
          selectedBackgroundColor: effectiveColorScheme.primary,
          selectedForegroundColor: effectiveColorScheme.onPrimary,
        ),
      ),
      filledButtonTheme: const FilledButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      elevatedButtonTheme: const ElevatedButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      outlinedButtonTheme: const OutlinedButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      textButtonTheme: const TextButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      iconButtonTheme: const IconButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        // ignore: deprecated_member_use, the only opt-in until it is the default.
        year2023: false,
        // The default inset would halve spinners sized to fit inside buttons.
        circularTrackPadding: EdgeInsets.zero,
      ),
      // ignore: deprecated_member_use, same opt-in as above.
      sliderTheme: const SliderThemeData(year2023: false),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: effectiveColorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            StyleConstants.radiusLargeIncreased,
          ),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            StyleConstants.radiusLargeIncreased,
          ),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            StyleConstants.radiusLargeIncreased,
          ),
          borderSide: BorderSide(color: effectiveColorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        backgroundColor: effectiveColorScheme.surfaceContainer,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? textTheme.labelMediumEmphasized?.copyWith(
                  color: effectiveColorScheme.secondary,
                )
              : textTheme.labelMedium?.copyWith(
                  color: effectiveColorScheme.onSurfaceVariant,
                ),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(StyleConstants.radiusExtraLarge),
          ),
        ),
        backgroundColor: effectiveColorScheme.surfaceBright,
        titleTextStyle: textTheme.headlineSmallEmphasized,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: effectiveColorScheme.surfaceContainer,
        indicatorShape: const StadiumBorder(),
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        backgroundColor: WidgetStatePropertyAll(
          effectiveColorScheme.surfaceBright,
        ),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(StyleConstants.radiusLarge),
            ),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StyleConstants.radiusLarge),
        ),
      ),
      listTileTheme: ListTileThemeData(
        minLeadingWidth: StyleConstants.iconSize,
        horizontalTitleGap: StyleConstants.pagePadding,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StyleConstants.cardRadius),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(StyleConstants.radiusExtraLarge),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        showDragHandle: true,
        backgroundColor: effectiveColorScheme.surface,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(StyleConstants.radiusMedium),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        variant: StyleVariant.material3Expressive,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        disabledElevation: 0,
      ),
      extensions: [AppSemanticColors.defaults(brightness)],
    );
  }

  static ColorScheme _withLayeredSurfaces(ColorScheme colorScheme) {
    final light = colorScheme.brightness == Brightness.light;
    // Content sits on the brightest layer in light and dark alike, so the light
    // page has to be tinted darker than the seed surface.
    final base = colorScheme.surface;
    final tint = colorScheme.primary;
    Color layer(double lightAlpha, double darkAlpha) =>
        _tintedSurface(base, tint, light ? lightAlpha : darkAlpha);

    return colorScheme.copyWith(
      surfaceContainerLowest: base,
      surface: layer(.055, 0),
      surfaceBright: layer(0, .12),
      surfaceContainerLow: layer(.07, .055),
      surfaceContainer: layer(.09, .08),
      surfaceContainerHigh: layer(.105, .12),
      surfaceContainerHighest: layer(.13, .19),
    );
  }

  static Color _tintedSurface(Color base, Color tint, double alpha) {
    return Color.alphaBlend(tint.withValues(alpha: alpha), base);
  }
}
