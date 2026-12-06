import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Two voices.
///
/// Archivo Narrow is the film's edge print: condensed, tabular, used for big
/// counts, headlines and the amber frame labels. Atkinson Hyperlegible
/// carries every sentence and control, chosen for legibility at a glance.
class AppTextStyles {
  AppTextStyles._();

  static const _tabular = [FontFeature.tabularFigures()];

  /// Large counts and screen headlines.
  static TextStyle display({
    double size = 32,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.bone,
  }) =>
      GoogleFonts.archivoNarrow(
        fontSize: size,
        fontWeight: weight,
        height: 1.0,
        letterSpacing: -0.01 * size,
        color: color,
        fontFeatures: _tabular,
      );

  /// Amber edge print: frame numbers and section labels, set in caps.
  static TextStyle edge({double size = 13, Color color = AppColors.edge}) =>
      GoogleFonts.archivoNarrow(
        fontSize: size,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.12 * size,
        color: color,
        fontFeatures: _tabular,
      );

  static TextStyle body({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.bone,
  }) =>
      GoogleFonts.atkinsonHyperlegible(
        fontSize: size,
        fontWeight: weight,
        height: 1.35,
        color: color,
      );

  static TextStyle bodySecondary({double size = 14}) =>
      body(size: size, color: AppColors.boneMuted);

  /// Button and control labels.
  static TextStyle label({double size = 16, Color color = AppColors.bone}) =>
      body(size: size, weight: FontWeight.w700, color: color);
}
