
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/moodesk_controller.dart';
import 'core/theme_controller.dart';
import 'core/moodesk_theme.dart';
import 'screens/splash_screen.dart';
import 'widgets/moodesk_widgets.dart';

class MoodeskApp extends StatelessWidget {
  const MoodeskApp({super.key, required this.controller});

  final MoodeskController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, child) {
        return MaterialApp(
          title: 'Moodesk',
          debugShowCheckedModeBanner: false,

          // Pengaturan tema gelap dan terang
          darkTheme: MoodeskTheme.dark,
          themeMode: ThemeController.instance.themeMode,

          // Tema terang
          theme: ThemeData(
            fontFamily: GoogleFonts.poppins().fontFamily,
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.background,

            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              primary: AppColors.primary,
              secondary: AppColors.purple,
              surface: Colors.white,
            ),

            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.ink,
              elevation: 0,
              centerTitle: false,
            ),

            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              margin: EdgeInsets.zero,
            ),

            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),

            textTheme: GoogleFonts.poppinsTextTheme(
              const TextTheme(
                headlineSmall: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
                titleLarge: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                ),
                titleMedium: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
                bodyMedium: TextStyle(
                  color: AppColors.ink,
                ),
                bodySmall: TextStyle(
                  color: AppColors.muted,
                ),
              ),
            ),
          ),

          home: SplashScreen(controller: controller),
        );
      },
    );
  }
}
