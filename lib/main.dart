import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tailorproo/Core/Theme/AppFonts.dart';
import 'AppColors.dart';
import 'Constants/Local/LocaleCubit.dart';
import 'Core/Network/api_client.dart';
import 'Core/notifications/notification_service.dart';
import 'Screens/DashboardScreen.dart';
import 'Screens/Auth/Screen/LoginScreen.dart';
import 'Screens/LanguagePickScreen.dart';
import 'Screens/SplashScreen.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Not awaited: the background handler registers straight away (before
  // runApp), while the permission prompt and FCM token fetch carry on behind
  // the first frame instead of holding the app on a blank screen.
  unawaited(NotificationService().initialize());

  ApiClient.onSessionExpired = _returnToLogin;

  final savedLocale = await LocaleCubit.getSavedLocale();

  runApp(
    BlocProvider(
      create: (_) => LocaleCubit(savedLocale),
      child: const MyApp(),
    ),
  );
}

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

/// Clears the screens and shows login, with a short note on why.
void _returnToLogin() {
  final navigator = _navigatorKey.currentState;
  if (navigator == null) return;
  navigator.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
  // Screens that were loading also fail with the server's raw (English)
  // error; give them a moment, clear theirs, and say it once in plain words.
  Future.delayed(const Duration(milliseconds: 400), () {
    final context = _navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (l10n == null || messenger == null) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l10n.sessionExpired)));
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = AppFonts.textTheme();

    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return MaterialApp(
          title: 'TailorPro',
          navigatorKey: _navigatorKey,
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('hi')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          builder: (context, child) {
            return SafeArea(top: false, child: child!);
          },

          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            fontFamily: AppFonts.family,
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.light,
              primary: AppColors.primary,
              onPrimary: AppColors.white,
              secondary: AppColors.black,
              onSecondary: AppColors.background,
              surface: AppColors.surface,
              onSurface: AppColors.black,
            ),
            textTheme: baseTextTheme.apply(
              bodyColor: AppColors.black,
              displayColor: AppColors.black,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.black,
              elevation: 0,
              titleTextStyle: AppFonts.style(
                color: AppColors.black,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            floatingActionButtonTheme: const FloatingActionButtonThemeData(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                minimumSize: const Size(64, 56),
                textStyle: AppFonts.style(fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          home: Builder(
            builder: (context) {
              return SplashScreen(
                onSessionResolved: (isLoggedIn) async {
                  final navigator = Navigator.of(context);
                  final next = MaterialPageRoute(
                    builder: (context) => isLoggedIn
                        ? const DashboardScreen()
                        : const LoginScreen(),
                  );
                  if (await LocaleCubit.hasChosenLocale()) {
                    navigator.pushReplacement(next);
                    return;
                  }
                  navigator.pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => LanguagePickScreen(
                        onPicked: () => navigator.pushReplacement(next),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
