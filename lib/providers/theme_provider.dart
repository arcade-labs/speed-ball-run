import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kThemeMode = 'themeMode';
const _kFontFamily = 'fontFamily';
const _kTextScaleMode = 'textScaleMode';
const _kTextScale = 'textScale';

/// Default font matches Contacts Ultra light preset.
const String defaultFontFamily = 'Nunito';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider._(this._prefs)
      : _themeMode = _readThemeMode(_prefs),
        _fontFamily = _prefs.getString(_kFontFamily),
        _textScaleMode = _prefs.getString(_kTextScaleMode) ?? 'auto',
        _textScale = _prefs.getDouble(_kTextScale) ?? 1.0;

  static Future<ThemeProvider> create() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemeProvider._(prefs);
  }

  final SharedPreferences _prefs;

  ThemeMode _themeMode;
  String? _fontFamily;
  String _textScaleMode;
  double _textScale;

  ThemeMode get themeMode => _themeMode;

  /// null = use the preset default ([defaultFontFamily]).
  /// '' = use system font (San Francisco on iOS).
  String? get fontFamilyOverride => _fontFamily;

  /// The effective font name shown in the app.
  String get effectiveFontFamily => _fontFamily ?? defaultFontFamily;

  String get textScaleMode => _textScaleMode;
  double get textScale => _textScale;

  static ThemeMode _readThemeMode(SharedPreferences prefs) {
    switch (prefs.getString(_kThemeMode)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.dark;
    }
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    _prefs.setString(_kThemeMode, value);
    notifyListeners();
  }

  /// Pass null to clear override (use preset default).
  /// Pass '' to use the system font.
  void setFontFamily(String? family) {
    if (_fontFamily == family) return;
    _fontFamily = family;
    if (family == null) {
      _prefs.remove(_kFontFamily);
    } else {
      _prefs.setString(_kFontFamily, family);
    }
    notifyListeners();
  }

  void setTextScaleMode(String mode) {
    if (_textScaleMode == mode) return;
    _textScaleMode = mode;
    _prefs.setString(_kTextScaleMode, mode);
    notifyListeners();
  }

  void setTextScale(double scale) {
    final clamped = scale.clamp(0.9, 1.6);
    if (_textScale == clamped) return;
    _textScale = clamped;
    _prefs.setDouble(_kTextScale, clamped);
    notifyListeners();
  }
}
