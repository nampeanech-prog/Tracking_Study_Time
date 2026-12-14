import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';
// import 'package:google_fonts/google_fonts.dart';

/// Brand colours used across the app.
class AppColors {
  AppColors._();

  static const navy = Color(0xFF141735);
  static const indigo = Color(0xFF2B2F7A);
  static const orange = Color(0xFFF5922A);
  static const green = Color(0xFF7DB82B);
  static const periwinkle = Color(0xFF5B5FE0);
  static const lavender = Color(0xFF8C86E6);
  static const sky = Color(0xFF86D9F0);
  static const yellow = Color(0xFFE8D400);
  static const bellBg = Color(0xFFB7CDD6);
}

/// Light and dark themes. Built lazily so Google Fonts is only touched after
/// Flutter has started.
class AppTheme {
  AppTheme._();

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.indigo,
      brightness: brightness,
    ).copyWith(
      primary: isDark ? AppColors.periwinkle : AppColors.indigo,
      onPrimary: Colors.white,
      secondary: AppColors.orange,
      surface: isDark ? const Color(0xFF12142B) : Colors.white,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      //textTheme: GoogleFonts.fredokaTextTheme(base.textTheme as TextTheme?),
      // Native-feeling slide + swipe-back on every platform.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final p in TargetPlatform.values)
            p: const CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Short helpers so screens stay readable.
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get cs => Theme.of(this).colorScheme;
  TextTheme get tt => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// Forces the light theme on a subtree (used by the welcome / auth screens,
/// whose logo artwork has a white background).
class LightScope extends StatelessWidget {
  const LightScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(data: AppTheme.light, child: child);
  }
}
