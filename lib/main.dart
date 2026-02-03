import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/user_provider.dart';

// Screens
import 'screens/welcome_screen.dart'; // Splash Screen
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/watchlist_screen.dart';
import 'screens/buy_screen.dart';
import 'screens/neft_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AppRoot());
}

/// ===== PROVIDER ROOT (REAL USER STATE) =====
class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => UserProvider(), // ✅ REAL (No mock)
        ),
      ],
      child: const MyApp(),
    );
  }
}

/// ===== MAIN APP =====
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Forex Earn",
      debugShowCheckedModeBanner: false,

      // ===== PROFESSIONAL FINTECH THEME =====
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: "Roboto",
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.light,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1565C0),
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1565C0),
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),

      // ===== SPLASH FIRST =====
      initialRoute: "/",

      routes: {
        // Splash / Welcome
        "/": (_) => const WelcomeScreen(),

        // Auth
        "/login": (_) => const LoginScreen(),
        "/signup": (_) => const SignupScreen(),

        // App
        "/home": (_) => const HomeScreen(),
        "/watchlist": (_) => const WatchlistScreen(),
        "/buy": (_) => const BuyScreen(),
        "/neft": (_) => const NeftScreen(),
      },
    );
  }
}
