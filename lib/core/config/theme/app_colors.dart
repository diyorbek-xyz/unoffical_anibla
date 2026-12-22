import 'package:material_ui/material_ui.dart';

class AppColors {
  static final primary = const Color(0xFF5CD5FB);
  static final secondary = Colors.green;

  static final darkColorScheme = ColorScheme.fromSeed(seedColor: primary, secondary: secondary, brightness: Brightness.dark);
  static final lightColorScheme = ColorScheme.fromSeed(seedColor: primary, secondary: secondary, brightness: Brightness.light);
}

extension AppColorScheme on BuildContext {
  ColorScheme get colors => ColorScheme.of(this);
}
