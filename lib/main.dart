import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'constants.dart';
import 'style.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        // add more providers here later
      ],
      child: const DukaLetuApp(),
    ),
  );
}

class DukaLetuApp extends StatelessWidget {
  const DukaLetuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppStyle.lightTheme,
      darkTheme: AppStyle.darkTheme,
      themeMode: themeProvider.themeMode as ThemeMode,
      initialRoute: AppRoutes.login,
      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.home: (context) => const MainScreen(),
      },
    );
  }
}