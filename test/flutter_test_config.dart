import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sweeper/core/theme/app_text_styles.dart';

/// Loads the bundled fonts (assets/google_fonts/) once, before any test runs.
/// Left to load lazily, a font lands after a test's tree is gone and Flutter
/// reports a frame callback still pending.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  AppTextStyles.display();
  AppTextStyles.edge();
  AppTextStyles.body();
  AppTextStyles.body(weight: FontWeight.w700);
  await GoogleFonts.pendingFonts();
  await testMain();
}
