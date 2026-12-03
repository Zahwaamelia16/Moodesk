
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/moodesk_controller.dart';
import 'core/theme_controller.dart';
import 'core/moodesk_theme.dart';
import 'screens/splash_screen.dart';
import 'widgets/moodesk_widgets.dart';
import 'dart:async';
import 'package:app_links/app_links.dart';
import 'screens/reset_password_screen.dart';

final GlobalKey<NavigatorState> moodeskNavigatorKey =
    GlobalKey<NavigatorState>();

class MoodeskApp extends StatefulWidget {
  const MoodeskApp({super.key, required this.controller});

  final MoodeskController controller;

  @override
  State<MoodeskApp> createState() => _MoodeskAppState();
}

class _MoodeskAppState extends State<MoodeskApp> {
  final AppLinks _appLinks = AppLinks();

  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    _listenToDeepLinks();
  }

  Future<void> _listenToDeepLinks() async {
    // Link ketika aplikasi dibuka dari kondisi tertutup.
    final initialUri = await _appLinks.getInitialLink();

    if (initialUri != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleDeepLink(initialUri);
      });
    }

    // Link ketika aplikasi sedang berjalan.
    _linkSubscription = _appLinks.uriLinkStream.listen(
      _handleDeepLink,
      onError: (error) {
        debugPrint('Deep link error: $error');
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme != 'moodesk' ||
        uri.host != 'reset-password') {
      return;
    }

    final token = uri.queryParameters['token'];

    if (token == null || token.isEmpty) {
      return;
    }

    moodeskNavigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(token: token),
      ),
    );
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, child) {
      return MaterialApp(
        navigatorKey: moodeskNavigatorKey,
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

            snackBarTheme: const SnackBarThemeData(
              backgroundColor: AppColors.ink,
              contentTextStyle: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              actionTextColor: Colors.white,
              behavior: SnackBarBehavior.floating,
              elevation: 6,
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

          home: SplashScreen(controller: widget.controller),
        );
      },
    );
  }
}
