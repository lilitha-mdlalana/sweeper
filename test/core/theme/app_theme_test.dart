import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sweeper/core/theme/app_theme.dart';
import 'package:sweeper/core/theme/app_colors.dart';

void main() {
  testWidgets('AppTheme.dark uses Material 3 on the rebate-black ground',
      (WidgetTester tester) async {
    final theme = AppTheme.dark;
    expect(theme.useMaterial3, isTrue);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppColors.rebate);
    expect(theme.colorScheme.primary, AppColors.bone);
    expect(theme.colorScheme.error, AppColors.pencil);
  });
}
