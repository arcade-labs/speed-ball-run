import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speed_ball_run/config/app_theme.dart';
import 'package:speed_ball_run/providers/auth_provider.dart' as app;
import 'package:speed_ball_run/providers/theme_provider.dart';
import 'package:speed_ball_run/screens/settings_screen.dart';
import 'helpers/mock_auth_provider.dart';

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
      theme: AppThemes.light(fontFamily: themeProvider.effectiveFontFamily),
      darkTheme: AppThemes.dark(fontFamily: themeProvider.effectiveFontFamily),
      themeMode: themeProvider.themeMode,
      home: child,
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SettingsScreen', () {
    testWidgets('renders Appearance and Account sections', (tester) async {
      final tp = await ThemeProvider.create();
      await tester.pumpWidget(_wrap(
        themeProvider: tp,
        child: const SettingsScreen(),
      ));

      expect(find.text('SETTINGS'), findsOneWidget);
      expect(find.text('APPEARANCE'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('ACCOUNT'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);
    });

    testWidgets('tapping Appearance opens the bottom sheet', (tester) async {
      final tp = await ThemeProvider.create();
      await tester.pumpWidget(_wrap(
        themeProvider: tp,
        child: const SettingsScreen(),
      ));

      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      expect(find.text('APPEARANCE'), findsNWidgets(2)); // section + sheet header
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Font'), findsOneWidget);
      expect(find.text('Text size'), findsOneWidget);
    });

    testWidgets('theme toggle updates ThemeProvider', (tester) async {
      final tp = await ThemeProvider.create();
      expect(tp.themeMode, ThemeMode.dark);

      await tester.pumpWidget(_wrap(
        themeProvider: tp,
        child: const SettingsScreen(),
      ));

      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      // Two mode buttons: light (sun) and dark (moon).
      // setThemeMode is deferred via addPostFrameCallback (the freeze
      // fix) — pump twice so the post-frame callback fires and the
      // resulting rebuild settles.
      final lightBtn = find.byIcon(Icons.light_mode_rounded).last;
      await tester.tap(lightBtn);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(tp.themeMode, ThemeMode.light);

      final darkBtn = find.byIcon(Icons.dark_mode_rounded).last;
      await tester.tap(darkBtn);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(tp.themeMode, ThemeMode.dark);
    });

    testWidgets('all 10 curated font chips render in order', (tester) async {
      final tp = await ThemeProvider.create();
      await tester.pumpWidget(_wrap(
        themeProvider: tp,
        child: const SettingsScreen(),
      ));

      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      // Same curated font list mirrored from Contacts Ultra.
      const expected = [
        'SF Pro',
        'Inter',
        'Outfit',
        'Manrope',
        'IBM Plex Sans',
        'Urbanist',
        'Nunito',
        'Sora',
        'Figtree',
        'Albert Sans',
      ];
      final scrollable = find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      );
      for (final name in expected) {
        await tester.scrollUntilVisible(find.text(name), 80,
            scrollable: scrollable);
        expect(find.text(name), findsOneWidget,
            reason: 'Expected font chip for "$name"');
      }
    });

    testWidgets('tapping a font chip updates the override', (tester) async {
      final tp = await ThemeProvider.create();
      await tester.pumpWidget(_wrap(
        themeProvider: tp,
        child: const SettingsScreen(),
      ));

      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      // Inter chip (index 1) is visible without scrolling.
      await tester.tap(find.text('Inter'));
      await tester.pumpAndSettle();
      expect(tp.fontFamilyOverride, 'Inter');
      expect(tp.effectiveFontFamily, 'Inter');

      // SF Pro chip (index 0) — also visible without scrolling — sets
      // override to '' (system font).
      await tester.tap(find.text('SF Pro'));
      await tester.pumpAndSettle();
      expect(tp.fontFamilyOverride, '');
      expect(tp.effectiveFontFamily, '');
    });

    testWidgets('text size: tapping Custom shows slider; auto hides it',
        (tester) async {
      final tp = await ThemeProvider.create();
      await tester.pumpWidget(_wrap(
        themeProvider: tp,
        child: const SettingsScreen(),
      ));

      await tester.tap(find.text('Appearance'));
      await tester.pumpAndSettle();

      // Auto by default → no Slider visible.
      expect(find.byType(Slider), findsNothing);

      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      expect(tp.textScaleMode, 'custom');
      expect(find.byType(Slider), findsOneWidget);

      // Drag slider to a new value.
      await tester.drag(find.byType(Slider), const Offset(80, 0));
      await tester.pumpAndSettle();
      expect(tp.textScale, greaterThan(1.0));

      await tester.tap(find.text('Automatic'));
      await tester.pumpAndSettle();
      expect(tp.textScaleMode, 'auto');
      expect(find.byType(Slider), findsNothing);
    });
  });
}
