import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wider/debugger/debugger_page.dart';
import 'package:wider/onboarding/onboarding_page.dart';
import 'package:wider/onboarding/welcome_page.dart';

const _spongeYellow = Color(0xFFFFD54F);
const _softSkyBlue = Color(0xFF81D4FA);
const _deepBlue = Color(0xFF1565C0);

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final baseScheme = ColorScheme.fromSeed(
    seedColor: _spongeYellow,
    brightness: brightness,
  );

  final colorScheme = baseScheme.copyWith(
    primary: _spongeYellow,
    onPrimary: Colors.black,
    secondary: _softSkyBlue,
    onSecondary: Colors.black,
    tertiary: _deepBlue,
    onTertiary: Colors.white,
    surface: isDark ? const Color(0xFF12151A) : const Color(0xFFFFFEF7),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Wider',
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: ThemeMode.system,
        home: const WelcomePage(),
        routes: {
          '/welcome': (context) => const WelcomePage(),
          '/permissions': (context) => const OnboardingPage(),
          '/debugger': (context) => const DebuggerPage(),
        },
      ),
    );
  }
}
