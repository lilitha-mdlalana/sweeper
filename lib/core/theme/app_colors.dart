import 'package:flutter/material.dart';

/// Sweep's contact-sheet palette.
///
/// The app lives on film-rebate black so photos read at their true tones.
/// Grease-pencil red is reserved for anything marked or deleted; edge-print
/// amber labels frames and counts. Nothing else carries colour.
class AppColors {
  AppColors._();

  /// Film rebate: the page ground behind everything.
  static const rebate = Color(0xFF0E0E0D);

  /// The strip a frame sits on; cards, rows, sheets.
  static const strip = Color(0xFF1C1B19);

  /// One step up from [strip]: pressed rows, selected pills, dialogs.
  static const raised = Color(0xFF26241F);

  /// The navigation bar: a half-step above [rebate].
  static const navBar = Color(0xFF151513);

  /// Hairlines and outlines.
  static const hairline = Color(0xFF34322C);
  static const outline = Color(0xFF4A473F);

  /// Bone: primary text and the Keep fill.
  static const bone = Color(0xFFEDEAE2);

  /// Secondary text on [rebate] and [strip] (≥7:1 on rebate).
  static const boneMuted = Color(0xFFA29E94);

  /// Grease pencil, as a fill behind white text (5:1 with white).
  static const pencil = Color(0xFFD42F25);

  /// Grease pencil, drawn on black or over photos: strokes and red text.
  static const pencilBright = Color(0xFFF2584A);

  /// Edge-print amber: frame numbers, edge labels, the favourite star.
  static const edge = Color(0xFFF2C230);

  /// Text on a [bone] fill.
  static const onBone = rebate;
}
