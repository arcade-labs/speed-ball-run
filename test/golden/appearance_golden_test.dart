import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speed_ball_run/config/app_theme.dart';
import 'package:speed_ball_run/providers/auth_provider.dart' as app;
import 'package:speed_ball_run/providers/theme_provider.dart';
import 'package:speed_ball_run/screens/settings_screen.dart';

import '../helpers/mock_auth_provider.dart';

const _phone = Size(390, 844);

Widget _wrap({
  required ThemeProvider themeProvider,
  required Widget child,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
      ChangeNotifierProvider<app.AuthProvider>(
        create: (_) => MockAuthProvider(),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppThemes.light(fontFamily: themeProvider.effectiveFontFamily),
      darkTheme: AppThemes.dark(fontFamily: themeProvider.effectiveFontFamily),
      themeMode: themeProvider.themeMode,
      home: Container(
        decoration: BoxDecoration(
          gradient: AppThemes.backgroundGradient(
            themeProvider.themeMode == ThemeMode.dark
                ? Brightness.dark
                : Brightness.light,
          ),
        ),
        child: child,
      ),
    ),
  );
}

Future<void> _setSurfaceSize(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(_phone);
  tester.view.physicalSize = _phone * tester.view.devicePixelRatio;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SettingsScreen golden', () {
    // Use the system font (override='') so theme building doesn't trigger
    // GoogleFonts network loads in the test harness.
    testWidgets('dark', (tester) async {
      await _setSurfaceSize(tester);
      final tp = await ThemeProvider.create();
      tp.setFontFamily('');
      tp.setThemeMode(ThemeMode.dark);

      await tester.pumpWidget(
          _wrap(themeProvider: tp, child: const SettingsScreen()));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/settings_screen_dark.png'),
      );
    });

    testWidgets('light', (tester) async {
      await _setSurfaceSize(tester);
      final tp = await ThemeProvider.create();
      tp.setFontFamily('');
      tp.setThemeMode(ThemeMode.light);

      await tester.pumpWidget(
          _wrap(themeProvider: tp, child: const SettingsScreen()));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/settings_screen_light.png'),
      );
    });
  });

  // NOTE: Goldens for the appearance sheet itself are intentionally omitted.
  // The sheet renders chip previews via GoogleFonts.getFont(...) which needs
  // to fetch fonts at runtime — the test harness has no network and we don't
  // bundle the .ttfs as assets. The widget tests in
  // `test/settings_screen_test.dart` already cover the sheet's structure +
  // interactions, so the visual diff is verified for the surrounding
  // SettingsScreen chrome only.
}
