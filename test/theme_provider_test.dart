import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speed_ball_run/providers/theme_provider.dart';

void main() {
  group('ThemeProvider', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('defaults: dark mode, Nunito font, auto text scale, 1.0 scale',
        () async {
      final provider = await ThemeProvider.create();
      expect(provider.themeMode, ThemeMode.dark);
      expect(provider.fontFamilyOverride, isNull);
      expect(provider.effectiveFontFamily, 'Nunito');
      expect(provider.textScaleMode, 'auto');
      expect(provider.textScale, 1.0);
    });

    test('setThemeMode persists across new instance', () async {
      final provider = await ThemeProvider.create();
      provider.setThemeMode(ThemeMode.light);
      expect(provider.themeMode, ThemeMode.light);

      final reloaded = await ThemeProvider.create();
      expect(reloaded.themeMode, ThemeMode.light);
    });

    test('setFontFamily persists; null clears override', () async {
      final provider = await ThemeProvider.create();
      provider.setFontFamily('Inter');
      expect(provider.fontFamilyOverride, 'Inter');
      expect(provider.effectiveFontFamily, 'Inter');

      final reloaded = await ThemeProvider.create();
      expect(reloaded.fontFamilyOverride, 'Inter');

      reloaded.setFontFamily(null);
      expect(reloaded.fontFamilyOverride, isNull);
      expect(reloaded.effectiveFontFamily, 'Nunito');
    });

    test('empty string font means system default', () async {
      final provider = await ThemeProvider.create();
      provider.setFontFamily('');
      expect(provider.fontFamilyOverride, '');
      expect(provider.effectiveFontFamily, '');
    });

    test('text scale clamps to [0.9, 1.6]', () async {
      final provider = await ThemeProvider.create();
      provider.setTextScale(0.5);
      expect(provider.textScale, 0.9);
      provider.setTextScale(2.0);
      expect(provider.textScale, 1.6);
      provider.setTextScale(1.2);
      expect(provider.textScale, 1.2);
    });

    test('text scale mode persists', () async {
      final provider = await ThemeProvider.create();
      provider.setTextScaleMode('custom');
      provider.setTextScale(1.4);

      final reloaded = await ThemeProvider.create();
      expect(reloaded.textScaleMode, 'custom');
      expect(reloaded.textScale, 1.4);
    });

    test('notifies listeners on each setter', () async {
      final provider = await ThemeProvider.create();
      var notifications = 0;
      provider.addListener(() => notifications++);

      provider.setThemeMode(ThemeMode.light);
      provider.setFontFamily('Inter');
      provider.setTextScaleMode('custom');
      provider.setTextScale(1.3);

      expect(notifications, 4);
    });

    test('does not notify when value unchanged', () async {
      final provider = await ThemeProvider.create();
      provider.setThemeMode(ThemeMode.light);

      var notifications = 0;
      provider.addListener(() => notifications++);
      provider.setThemeMode(ThemeMode.light);
      expect(notifications, 0);
    });
  });
}
