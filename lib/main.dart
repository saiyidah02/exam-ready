import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/splash_screen.dart';
import 'screens/lock_screen.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.instance.initialize();
  runApp(const ExamReadyApp());
}

class ExamReadyApp extends StatelessWidget {
  const ExamReadyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([settings.darkMode, settings.language]),
      builder: (context, child) {
        final isDark = settings.darkMode.value;
        return MaterialApp(
          title: 'ExamReady',
          debugShowCheckedModeBanner: false,
          locale: Locale(settings.language.value),
          supportedLocales: const [Locale('en'), Locale('ms')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

          theme: ThemeData(
            useMaterial3: true,
            colorScheme:
                ColorScheme.fromSeed(
                  seedColor: const Color(0xFF244E68),
                  brightness: Brightness.light,
                ).copyWith(
                  secondary: const Color(0xFF2A8C82),
                  surface: const Color(0xFFF4F6F7),
                ),
            scaffoldBackgroundColor: const Color(0xFFF4F6F7),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF4F6F7),
              foregroundColor: Color(0xFF17324D),
              surfaceTintColor: Colors.transparent,
              elevation: 0,
            ),
            cardTheme: const CardThemeData(
              color: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 1,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xFFDCECE9),
              elevation: 0,
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                return TextStyle(
                  fontSize: 12,
                  fontWeight: states.contains(WidgetState.selected)
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: states.contains(WidgetState.selected)
                      ? const Color(0xFF17324D)
                      : const Color(0xFF71808A),
                );
              }),
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme:
                ColorScheme.fromSeed(
                  seedColor: const Color(0xFF244E68),
                  brightness: Brightness.dark,
                ).copyWith(
                  primary: const Color(0xFF4C8DAD),
                  secondary: const Color(0xFF63B5AC),
                  surface: const Color(0xFF0F1B26),
                ),
            scaffoldBackgroundColor: const Color(0xFF0B1620),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0B1620),
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
            ),
            cardTheme: const CardThemeData(
              color: Color(0xFF152331),
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFF101C28),
              indicatorColor: const Color(0xFF244E68),
              elevation: 0,
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                return TextStyle(
                  fontSize: 12,
                  fontWeight: states.contains(WidgetState.selected)
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: states.contains(WidgetState.selected)
                      ? Colors.white
                      : Colors.white70,
                );
              }),
            ),
          ),

          builder: (context, child) => ValueListenableBuilder<bool>(
            valueListenable: settings.appLocked,
            builder: (context, locked, _) =>
                locked ? const LockScreen() : child!,
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
