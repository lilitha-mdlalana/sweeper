import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static const _pill = StadiumBorder();
  static const _buttonSize = Size(64, 56);

  static ColorScheme get _scheme => const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.bone,
        onPrimary: AppColors.onBone,
        primaryContainer: AppColors.raised,
        onPrimaryContainer: AppColors.bone,
        // Amber is edge print only (frame numbers, edge labels, the star),
        // so no Material role is allowed to pick it up.
        secondary: AppColors.bone,
        onSecondary: AppColors.onBone,
        secondaryContainer: AppColors.raised,
        onSecondaryContainer: AppColors.bone,
        tertiary: AppColors.bone,
        onTertiary: AppColors.onBone,
        error: AppColors.pencil,
        onError: Colors.white,
        errorContainer: Color(0xFF3A1612),
        onErrorContainer: AppColors.pencilBright,
        surface: AppColors.rebate,
        onSurface: AppColors.bone,
        onSurfaceVariant: AppColors.boneMuted,
        surfaceContainerLowest: AppColors.rebate,
        surfaceContainerLow: Color(0xFF151513),
        surfaceContainer: AppColors.strip,
        surfaceContainerHigh: AppColors.raised,
        surfaceContainerHighest: Color(0xFF2F2D27),
        outline: AppColors.outline,
        outlineVariant: AppColors.hairline,
        inverseSurface: AppColors.bone,
        onInverseSurface: AppColors.rebate,
        inversePrimary: AppColors.rebate,
        shadow: Colors.black,
        scrim: Colors.black,
        surfaceTint: Colors.transparent,
      );

  static ThemeData get dark {
    final scheme = _scheme;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.rebate,
      canvasColor: AppColors.rebate,
      splashFactory: InkSparkle.splashFactory,
      textTheme: TextTheme(
        displayLarge: AppTextStyles.display(size: 56),
        displayMedium: AppTextStyles.display(size: 44),
        displaySmall: AppTextStyles.display(size: 36),
        headlineLarge: AppTextStyles.display(size: 32),
        headlineMedium: AppTextStyles.display(size: 28),
        headlineSmall: AppTextStyles.display(size: 24),
        titleLarge: AppTextStyles.body(size: 20, weight: FontWeight.w700),
        titleMedium: AppTextStyles.body(size: 16, weight: FontWeight.w700),
        titleSmall: AppTextStyles.body(size: 14, weight: FontWeight.w700),
        bodyLarge: AppTextStyles.body(size: 16),
        bodyMedium: AppTextStyles.body(size: 15),
        bodySmall: AppTextStyles.bodySecondary(size: 13),
        labelLarge: AppTextStyles.label(size: 15),
        labelMedium: AppTextStyles.label(size: 13),
        labelSmall: AppTextStyles.edge(size: 11),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.rebate,
        foregroundColor: AppColors.bone,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.body(size: 20, weight: FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _buttonSize,
          shape: _pill,
          backgroundColor: AppColors.bone,
          foregroundColor: AppColors.onBone,
          disabledBackgroundColor: AppColors.raised,
          disabledForegroundColor: AppColors.boneMuted,
          textStyle: AppTextStyles.label(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _buttonSize,
          shape: _pill,
          foregroundColor: AppColors.bone,
          side: const BorderSide(color: AppColors.outline),
          textStyle: AppTextStyles.label(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: AppColors.bone,
          textStyle: AppTextStyles.label(size: 15),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: AppColors.bone,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBar,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.raised,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
              color: states.contains(WidgetState.selected) ? AppColors.bone : AppColors.boneMuted,
            )),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => AppTextStyles.body(
              size: 12,
              weight: FontWeight.w700,
              color: states.contains(WidgetState.selected) ? AppColors.bone : AppColors.boneMuted,
            )),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: AppColors.pencil,
        textColor: Colors.white,
        textStyle: AppTextStyles.edge(size: 11, color: Colors.white),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bone,
        contentTextStyle: AppTextStyles.body(size: 15, weight: FontWeight.w700, color: AppColors.onBone),
        actionTextColor: AppColors.pencil,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.strip,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: AppTextStyles.display(size: 26),
        contentTextStyle: AppTextStyles.bodySecondary(size: 15),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.strip,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.outline,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: AppColors.boneMuted,
        textColor: AppColors.bone,
        titleTextStyle: AppTextStyles.body(size: 16, weight: FontWeight.w700),
        subtitleTextStyle: AppTextStyles.bodySecondary(size: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        minVerticalPadding: 12,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppColors.rebate : AppColors.boneMuted),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppColors.bone : AppColors.raised),
        trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppColors.bone : AppColors.outline),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.boneMuted,
          selectedBackgroundColor: AppColors.bone,
          selectedForegroundColor: AppColors.onBone,
          side: const BorderSide(color: AppColors.outline),
          textStyle: AppTextStyles.label(size: 14),
          minimumSize: const Size(0, 48),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.bone,
        linearTrackColor: AppColors.raised,
        circularTrackColor: Colors.transparent,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.hairline, thickness: 1, space: 1),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.bone,
        selectionColor: Color(0x55EDEAE2),
        selectionHandleColor: AppColors.bone,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      }),
    );
  }
}
