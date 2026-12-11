import 'package:flutter/material.dart';
import 'screens/project_hub_screen.dart';

abstract final class CutClubColors {
  static const background = Color(0xFF090B10);
  static const panel = Color(0xFF11151D);
  static const panelRaised = Color(0xFF171D28);
  static const border = Color(0xFF252D3A);
  static const violet = Color(0xFF9B7BFF);
  static const mint = Color(0xFF65D6C5);
  static const textMuted = Color(0xFF8993A4);
  static const danger = Color(0xFFFF6B78);
}

class CutClubApp extends StatelessWidget {
  const CutClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    const scheme = ColorScheme.dark(
      primary: CutClubColors.violet,
      secondary: CutClubColors.mint,
      surface: CutClubColors.panel,
      error: CutClubColors.danger,
    );

    return MaterialApp(
      title: 'Cut Club',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: scheme,
        scaffoldBackgroundColor: CutClubColors.background,
        canvasColor: CutClubColors.panel,
        dividerColor: CutClubColors.border,
        appBarTheme: const AppBarTheme(
          backgroundColor: CutClubColors.background,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: CutClubColors.panel,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: CutClubColors.border),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: CutClubColors.panelRaised,
          hintStyle: const TextStyle(color: CutClubColors.textMuted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: CutClubColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: CutClubColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: CutClubColors.violet),
          ),
        ),
        sliderTheme: const SliderThemeData(
          showValueIndicator: ShowValueIndicator.never,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: CutClubColors.panelRaised,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      home: const ProjectHubScreen(),
    );
  }
}
