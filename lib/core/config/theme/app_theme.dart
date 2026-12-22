import 'package:application/core/config/theme/app_colors.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppThemes {
  static final darkTheme = _themeBuilder(AppColors.darkColorScheme);
  static final lightTheme = _themeBuilder(AppColors.lightColorScheme);

  static ThemeData _themeBuilder(ColorScheme colorScheme) => ThemeData(
    colorScheme: colorScheme,
    useMaterial3: true,
    useSystemColors: true,
    fontFamily: GoogleFonts.googleSansFlex().fontFamily,
    pageTransitionsTheme: pageTransitions,
    filledButtonTheme: FilledButtonThemeData(variant: .material3Expressive),
    elevatedButtonTheme: ElevatedButtonThemeData(variant: .material3Expressive),
    outlinedButtonTheme: OutlinedButtonThemeData(variant: .material3Expressive),
    iconButtonTheme: IconButtonThemeData(variant: .material3Expressive),
    textButtonTheme: TextButtonThemeData(variant: .material3Expressive),
    floatingActionButtonTheme: FloatingActionButtonThemeData(variant: .material3Expressive),
    splashColor: colorScheme.primary.withAlpha(25),
    highlightColor: colorScheme.primary.withAlpha(25),
    hoverColor: colorScheme.primary.withAlpha(25),
    searchBarTheme: SearchBarThemeData(constraints: const BoxConstraints(minWidth: 0.0, maxWidth: 800.0, minHeight: 56.0)),
  );

  static const pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
    },
  );

  static ButtonStyle getErrorButtonStyle(BuildContext context) => ButtonStyle(
    backgroundColor: WidgetStatePropertyAll(context.colors.error),
    foregroundColor: WidgetStatePropertyAll(context.colors.onError),
  );

  static ButtonStyle getPrimaryButtonStyle(BuildContext context) => ButtonStyle(
    backgroundColor: WidgetStatePropertyAll(context.colors.primary),
    foregroundColor: WidgetStatePropertyAll(context.colors.onPrimary),
  );
}

extension FontSize on BuildContext {
  TextTheme get textTheme => Theme.of(this).textTheme;
  ButtonStyles get buttonVariant => ButtonStyles(this);
}

class ButtonStyles {
  final BuildContext context;
  const ButtonStyles(this.context);

  ButtonStyle get rectangle => ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(100, 50)),
    maximumSize: WidgetStatePropertyAll(Size(double.infinity, 60)),
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(7))),
    textStyle: WidgetStatePropertyAll(context.textTheme.titleMedium),
  );
}
