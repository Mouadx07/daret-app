import 'package:flutter/material.dart';

/// Familles de polices embarquées (voir pubspec.yaml).
abstract final class AppFonts {
  static const display = 'BricolageGrotesque';
  static const body = 'Manrope';
  static const tabular = [FontFeature.tabularFigures()];
}

/// Palette "Majorelle" : jetons de couleur clair / sombre.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color bg;
  final Color bgGlow;
  final Color surface;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textMuted;
  final Color textFaint;
  final Color majorelle;
  final LinearGradient heroGradient;
  final Color onMajorelle;
  final Color accentText;
  final Color progress;
  final Color primarySoft;
  final Color primarySoftText;
  final Color saffron;
  final Color onSaffron;
  final Color saffronSoft;
  final Color saffronSoftText;
  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color upcoming;
  final Color track;
  final Color inverse;
  final Color onInverse;

  const AppColors({
    required this.bg,
    required this.bgGlow,
    required this.surface,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textMuted,
    required this.textFaint,
    required this.majorelle,
    required this.heroGradient,
    required this.onMajorelle,
    required this.accentText,
    required this.progress,
    required this.primarySoft,
    required this.primarySoftText,
    required this.saffron,
    required this.onSaffron,
    required this.saffronSoft,
    required this.saffronSoftText,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.upcoming,
    required this.track,
    required this.inverse,
    required this.onInverse,
  });

  static const _heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0, 0.55, 1],
    colors: [Color(0xFF4A3AC4), Color(0xFF6050DC), Color(0xFF7C5FEE)],
  );

  static const light = AppColors(
    bg: Color(0xFFF5F4FA),
    bgGlow: Color(0x216050DC),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE2DFF0),
    divider: Color(0xFFECEAF5),
    textPrimary: Color(0xFF120F2E),
    textMuted: Color(0xFF5E5A7A),
    textFaint: Color(0xFF8E8AA8),
    majorelle: Color(0xFF6050DC),
    heroGradient: _heroGradient,
    onMajorelle: Color(0xFFFFFFFF),
    accentText: Color(0xFF6050DC),
    progress: Color(0xFF6050DC),
    primarySoft: Color(0xFFECE9FD),
    primarySoftText: Color(0xFF3E2FB8),
    saffron: Color(0xFFF0A532),
    onSaffron: Color(0xFF120F2E),
    saffronSoft: Color(0xFFFCEFD6),
    saffronSoftText: Color(0xFF8A5A00),
    success: Color(0xFF1F7A4D),
    successSoft: Color(0xFFDDF3E7),
    danger: Color(0xFFB4361F),
    dangerSoft: Color(0xFFFBE3DD),
    upcoming: Color(0xFFD2CEE5),
    track: Color(0xFFE4E1F0),
    inverse: Color(0xFF120F2E),
    onInverse: Color(0xFFFFFFFF),
  );

  static const dark = AppColors(
    bg: Color(0xFF09081A),
    bgGlow: Color(0x6B6050DC),
    surface: Color(0xFF15132E),
    border: Color(0xFF2A2650),
    divider: Color(0xFF1E1B3D),
    textPrimary: Color(0xFFF1EFFF),
    textMuted: Color(0xFFA29FC4),
    textFaint: Color(0xFF6F6B99),
    majorelle: Color(0xFF6050DC),
    heroGradient: _heroGradient,
    onMajorelle: Color(0xFFFFFFFF),
    accentText: Color(0xFFA99BFF),
    progress: Color(0xFF7C6CF5),
    primarySoft: Color(0xFF241F57),
    primarySoftText: Color(0xFFC9C0FF),
    saffron: Color(0xFFF0A532),
    onSaffron: Color(0xFF09081A),
    saffronSoft: Color(0xFF2A2412),
    saffronSoftText: Color(0xFFF0A532),
    success: Color(0xFF5FD39A),
    successSoft: Color(0xFF10291D),
    danger: Color(0xFFFF8A75),
    dangerSoft: Color(0xFF2D1512),
    upcoming: Color(0xFF3A3566),
    track: Color(0xFF2A2650),
    inverse: Color(0xFFF1EFFF),
    onInverse: Color(0xFF09081A),
  );

  @override
  AppColors copyWith({
    Color? bg,
    Color? bgGlow,
    Color? surface,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textMuted,
    Color? textFaint,
    Color? majorelle,
    LinearGradient? heroGradient,
    Color? onMajorelle,
    Color? accentText,
    Color? progress,
    Color? primarySoft,
    Color? primarySoftText,
    Color? saffron,
    Color? onSaffron,
    Color? saffronSoft,
    Color? saffronSoftText,
    Color? success,
    Color? successSoft,
    Color? danger,
    Color? dangerSoft,
    Color? upcoming,
    Color? track,
    Color? inverse,
    Color? onInverse,
  }) =>
      AppColors(
        bg: bg ?? this.bg,
        bgGlow: bgGlow ?? this.bgGlow,
        surface: surface ?? this.surface,
        border: border ?? this.border,
        divider: divider ?? this.divider,
        textPrimary: textPrimary ?? this.textPrimary,
        textMuted: textMuted ?? this.textMuted,
        textFaint: textFaint ?? this.textFaint,
        majorelle: majorelle ?? this.majorelle,
        heroGradient: heroGradient ?? this.heroGradient,
        onMajorelle: onMajorelle ?? this.onMajorelle,
        accentText: accentText ?? this.accentText,
        progress: progress ?? this.progress,
        primarySoft: primarySoft ?? this.primarySoft,
        primarySoftText: primarySoftText ?? this.primarySoftText,
        saffron: saffron ?? this.saffron,
        onSaffron: onSaffron ?? this.onSaffron,
        saffronSoft: saffronSoft ?? this.saffronSoft,
        saffronSoftText: saffronSoftText ?? this.saffronSoftText,
        success: success ?? this.success,
        successSoft: successSoft ?? this.successSoft,
        danger: danger ?? this.danger,
        dangerSoft: dangerSoft ?? this.dangerSoft,
        upcoming: upcoming ?? this.upcoming,
        track: track ?? this.track,
        inverse: inverse ?? this.inverse,
        onInverse: onInverse ?? this.onInverse,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      bg: l(bg, other.bg),
      bgGlow: l(bgGlow, other.bgGlow),
      surface: l(surface, other.surface),
      border: l(border, other.border),
      divider: l(divider, other.divider),
      textPrimary: l(textPrimary, other.textPrimary),
      textMuted: l(textMuted, other.textMuted),
      textFaint: l(textFaint, other.textFaint),
      majorelle: l(majorelle, other.majorelle),
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      onMajorelle: l(onMajorelle, other.onMajorelle),
      accentText: l(accentText, other.accentText),
      progress: l(progress, other.progress),
      primarySoft: l(primarySoft, other.primarySoft),
      primarySoftText: l(primarySoftText, other.primarySoftText),
      saffron: l(saffron, other.saffron),
      onSaffron: l(onSaffron, other.onSaffron),
      saffronSoft: l(saffronSoft, other.saffronSoft),
      saffronSoftText: l(saffronSoftText, other.saffronSoftText),
      success: l(success, other.success),
      successSoft: l(successSoft, other.successSoft),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      upcoming: l(upcoming, other.upcoming),
      track: l(track, other.track),
      inverse: l(inverse, other.inverse),
      onInverse: l(onInverse, other.onInverse),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>() ?? AppColors.light;
  TextTheme get text => Theme.of(this).textTheme;
}

ThemeData buildTheme() => _build(AppColors.light, Brightness.light);

ThemeData buildDarkTheme() => _build(AppColors.dark, Brightness.dark);

TextTheme _textTheme(AppColors c) {
  TextStyle display(double size, {double spacing = 0, Color? color}) => TextStyle(
        fontFamily: AppFonts.display,
        fontSize: size,
        fontWeight: FontWeight.w800,
        letterSpacing: spacing,
        height: 1.15,
        color: color ?? c.textPrimary,
        fontFeatures: AppFonts.tabular,
      );
  TextStyle body(double size, FontWeight weight, {Color? color, double spacing = 0}) => TextStyle(
        fontFamily: AppFonts.body,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: spacing,
        height: 1.35,
        color: color ?? c.textPrimary,
        fontFeatures: AppFonts.tabular,
      );
  return TextTheme(
    // Montant du hero
    displayLarge: display(58, spacing: -2.3).copyWith(height: 1),
    // Centre du cadran
    displayMedium: display(44, spacing: -1.7).copyWith(height: 1),
    displaySmall: display(34, spacing: -1),
    headlineLarge: display(32, spacing: -0.6),
    // Titre d'écran
    headlineMedium: display(28, spacing: -0.56),
    headlineSmall: display(24, spacing: -0.4),
    // Titre de section
    titleLarge: display(20, spacing: -0.2),
    // Titre de carte
    titleMedium: body(15, FontWeight.w800),
    titleSmall: body(14, FontWeight.w700),
    bodyLarge: body(15, FontWeight.w500),
    bodyMedium: body(14, FontWeight.w500),
    // Légende
    bodySmall: body(12.5, FontWeight.w500, color: c.textMuted),
    labelLarge: body(14, FontWeight.w700),
    labelMedium: body(12, FontWeight.w700),
    // Micro-label en capitales
    labelSmall: body(11, FontWeight.w800, color: c.textMuted, spacing: 1.3),
  );
}

ThemeData _build(AppColors c, Brightness brightness) {
  final text = _textTheme(c);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.majorelle,
    onPrimary: c.onMajorelle,
    primaryContainer: c.primarySoft,
    onPrimaryContainer: c.primarySoftText,
    secondary: c.accentText,
    onSecondary: c.onMajorelle,
    secondaryContainer: c.primarySoft,
    onSecondaryContainer: c.primarySoftText,
    tertiary: c.saffron,
    onTertiary: c.onSaffron,
    tertiaryContainer: c.saffronSoft,
    onTertiaryContainer: c.saffronSoftText,
    error: c.danger,
    onError: c.surface,
    errorContainer: c.dangerSoft,
    onErrorContainer: c.danger,
    surface: c.surface,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textMuted,
    surfaceDim: c.bg,
    surfaceBright: c.surface,
    surfaceContainerLowest: c.surface,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surface,
    surfaceContainerHighest: c.track,
    outline: c.border,
    outlineVariant: c.divider,
    shadow: Colors.transparent,
    scrim: c.inverse.withValues(alpha: 0.5),
    inverseSurface: c.inverse,
    onInverseSurface: c.onInverse,
    inversePrimary: c.accentText,
    surfaceTint: Colors.transparent,
  );

  final pillShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(999));
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
  final buttonText = text.titleMedium!.copyWith(color: null);
  OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [c],
    fontFamily: AppFonts.body,
    textTheme: text,
    primaryTextTheme: text.apply(bodyColor: c.onMajorelle, displayColor: c.onMajorelle),
    // Le fond (couleur + halo) est peint une seule fois sous le Navigator.
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: c.surface,
    cardColor: c.surface,
    dividerColor: c.divider,
    hintColor: c.textFaint,
    disabledColor: c.textFaint,
    splashFactory: InkRipple.splashFactory,
    splashColor: c.majorelle.withValues(alpha: 0.06),
    highlightColor: c.majorelle.withValues(alpha: 0.04),
    hoverColor: c.majorelle.withValues(alpha: 0.04),
    focusColor: c.majorelle.withValues(alpha: 0.10),
    iconTheme: IconThemeData(color: c.textPrimary, size: 22),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeThroughPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeThroughPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeThroughPageTransitionsBuilder(),
        TargetPlatform.windows: FadeThroughPageTransitionsBuilder(),
        TargetPlatform.linux: FadeThroughPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeThroughPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: c.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 20,
      iconTheme: IconThemeData(color: c.textPrimary, size: 22),
      actionsIconTheme: IconThemeData(color: c.textPrimary, size: 22),
      titleTextStyle: text.titleLarge!.copyWith(fontSize: 21),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(vertical: 5),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      backgroundColor: Colors.transparent,
      collapsedBackgroundColor: Colors.transparent,
      iconColor: c.accentText,
      collapsedIconColor: c.textMuted,
      textColor: c.textPrimary,
      collapsedTextColor: c.textPrimary,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.textMuted,
      textColor: c.textPrimary,
      titleTextStyle: text.titleSmall,
      subtitleTextStyle: text.bodySmall,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: text.bodyMedium!.copyWith(color: c.textMuted),
      floatingLabelStyle: text.bodyMedium!.copyWith(color: c.accentText, fontWeight: FontWeight.w700),
      hintStyle: text.bodyMedium!.copyWith(color: c.textFaint),
      helperStyle: text.bodySmall,
      errorStyle: text.bodySmall!.copyWith(color: c.danger),
      prefixIconColor: c.textMuted,
      suffixIconColor: c.textMuted,
      border: inputBorder(c.border),
      enabledBorder: inputBorder(c.border),
      disabledBorder: inputBorder(c.divider),
      focusedBorder: inputBorder(c.accentText, 1.5),
      errorBorder: inputBorder(c.danger),
      focusedErrorBorder: inputBorder(c.danger, 1.5),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accentText,
      selectionColor: c.accentText.withValues(alpha: 0.25),
      selectionHandleColor: c.accentText,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.majorelle,
        foregroundColor: c.onMajorelle,
        disabledBackgroundColor: c.track,
        disabledForegroundColor: c.textFaint,
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        elevation: 0,
        textStyle: buttonText,
        shape: buttonShape,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.majorelle,
        foregroundColor: c.onMajorelle,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size.fromHeight(54),
        textStyle: buttonText,
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.textPrimary,
        backgroundColor: c.surface,
        disabledForegroundColor: c.textFaint,
        side: BorderSide(color: c.border),
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        textStyle: buttonText,
        shape: buttonShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accentText,
        disabledForegroundColor: c.textFaint,
        textStyle: text.labelLarge,
        shape: pillShape,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: c.textPrimary),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.majorelle,
      foregroundColor: c.onMajorelle,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: 0,
      height: 66,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return text.labelSmall!.copyWith(
          letterSpacing: 0,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: selected ? c.accentText : c.textMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? c.accentText : c.textMuted, size: 22);
      }),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: c.primarySoft,
      disabledColor: c.track,
      checkmarkColor: c.primarySoftText,
      side: BorderSide(color: c.border),
      shape: pillShape,
      labelStyle: text.labelMedium!.copyWith(color: c.textPrimary),
      secondaryLabelStyle: text.labelMedium!.copyWith(color: c.primarySoftText),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      elevation: 0,
      pressElevation: 0,
      showCheckmark: false,
      surfaceTintColor: Colors.transparent,
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: c.saffron,
      textColor: c.onSaffron,
      textStyle: text.labelSmall!.copyWith(letterSpacing: 0, fontSize: 10),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.textMuted),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: c.border,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.inverse,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.onInverse, fontWeight: FontWeight.w600),
      actionTextColor: c.saffron,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.progress,
      linearTrackColor: c.track,
      circularTrackColor: Colors.transparent,
      refreshBackgroundColor: c.surface,
      linearMinHeight: 8,
      borderRadius: BorderRadius.circular(4),
    ),
    dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onMajorelle : c.textFaint,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.majorelle : c.track,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : c.border,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.majorelle : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(c.onMajorelle),
      side: BorderSide(color: c.border, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.majorelle : c.textFaint,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primarySoft : c.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primarySoftText : c.textMuted,
        ),
        side: WidgetStatePropertyAll(BorderSide(color: c.border)),
        textStyle: WidgetStatePropertyAll(text.labelMedium),
        shape: WidgetStatePropertyAll(pillShape),
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: c.accentText,
      unselectedLabelColor: c.textMuted,
      labelStyle: text.labelLarge,
      unselectedLabelStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w600),
      indicatorColor: c.accentText,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: c.divider,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      textStyle: text.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: c.border),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      headerBackgroundColor: c.majorelle,
      headerForegroundColor: c.onMajorelle,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: c.inverse, borderRadius: BorderRadius.circular(10)),
      textStyle: text.labelMedium!.copyWith(color: c.onInverse),
    ),
  );
}

/// Transition "fondu enchaîné" : la page sortante s'efface puis l'entrante apparaît.
/// Adaptée au fond partagé (les Scaffold sont transparents).
class FadeThroughPageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeThroughPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.35, 1, curve: Curves.easeOutCubic),
      reverseCurve: const Interval(0.35, 1, curve: Curves.easeInCubic),
    );
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: const Interval(0, 0.35, curve: Curves.easeIn),
      reverseCurve: const Interval(0, 0.35, curve: Curves.easeOut),
    );
    return FadeTransition(
      opacity: ReverseAnimation(exit),
      child: FadeTransition(
        opacity: enter,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1).animate(enter),
          child: child,
        ),
      ),
    );
  }
}

/// Fond de l'application : couleur `bg` et halo radial en haut de l'écran.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Avec un dégradé, BoxDecoration ignore `color` : on superpose les deux.
    return ColoredBox(
      color: c.bg,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -1.14),
            radius: 1,
            stops: const [0, 0.7],
            colors: [c.bgGlow, c.bgGlow.withValues(alpha: 0)],
            transform: const _EllipseTransform(widthFactor: 1.3, heightFactor: 0.4),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Étire le dégradé radial en ellipse (130 % × 40 % de l'écran).
class _EllipseTransform extends GradientTransform {
  final double widthFactor;
  final double heightFactor;
  const _EllipseTransform({required this.widthFactor, required this.heightFactor});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    // Le RadialGradient se base sur le plus petit côté ; on le ramène à 1×1
    // puis on applique les proportions voulues autour du centre.
    final shortest = bounds.shortestSide;
    final sx = bounds.width * widthFactor / shortest;
    final sy = bounds.height * heightFactor / shortest;
    final cx = bounds.center.dx;
    final cy = bounds.top + bounds.height * -0.07;
    return Matrix4.identity()
      ..translate(cx, cy)
      ..scale(sx, sy)
      ..translate(-cx, -cy);
  }
}
