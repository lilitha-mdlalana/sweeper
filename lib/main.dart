import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_theme.dart';
import 'core/navigation/app_shell.dart';
import 'features/settings/presentation/permission_screen.dart';
import 'features/settings/presentation/permission_providers.dart';
import 'features/settings/presentation/privacy_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts ship in assets/google_fonts/: Sweep never fetches anything, so
  // "nothing leaves your phone" holds for type too.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final family in ['ArchivoNarrow', 'AtkinsonHyperlegible']) {
      final text = await rootBundle.loadString('assets/google_fonts/OFL-$family.txt');
      yield LicenseEntryWithLineBreaks(['google_fonts'], text);
    }
  });
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const ProviderScope(child: SweepApp()));
}

class SweepApp extends ConsumerWidget {
  const SweepApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permission = ref.watch(permissionStatusProvider);

    return MaterialApp(
      title: 'Sweep',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: permission.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, StackTrace stackTrace) => const Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text("Couldn't check photo access. Close Sweep and open it again."),
            ),
          ),
        ),
        data: (state) {
          switch (state) {
            case PermissionState.granted:
              return const AppShell();
            case PermissionState.permanentlyDenied:
              return PermissionScreen(
                permanentlyDenied: true,
                onAllowPressed: () =>
                    ref.read(permissionStatusProvider.notifier).openSettings(),
                onPrivacyPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                ),
              );
            case PermissionState.unknown:
            case PermissionState.denied:
              return PermissionScreen(
                onAllowPressed: () =>
                    ref.read(permissionStatusProvider.notifier).request(),
                onPrivacyPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                ),
              );
          }
        },
      ),
    );
  }
}
