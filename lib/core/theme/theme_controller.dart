import 'package:material_ui/material_ui.dart';

/// App-wide controller for switching between light and dark themes.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController._() : super(ThemeMode.light);

  static final ThemeController instance = ThemeController._();

  bool get isDark => value == ThemeMode.dark;

  void setDarkMode(bool enabled) {
    value = enabled ? ThemeMode.dark : ThemeMode.light;
  }

  void toggle() {
    setDarkMode(!isDark);
  }
}
