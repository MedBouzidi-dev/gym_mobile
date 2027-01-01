import 'package:flutter/material.dart';
import 'package:gym_mobile/layouts/calendar.dart';
import 'package:gym_mobile/layouts/body_measurements.dart';
import 'package:gym_mobile/layouts/Food.dart';
import 'package:gym_mobile/layouts/Profil.dart';
import 'package:gym_mobile/layouts/Workout.dart';
import 'package:gym_mobile/layouts/dashboard.dart';
import 'package:gym_mobile/layouts/exercices.dart';
import 'package:gym_mobile/layouts/home.dart';
import 'package:gym_mobile/layouts/inscription.dart';
import 'package:gym_mobile/layouts/login.dart';
import 'package:gym_mobile/services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _loading = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final user = await AuthService().getLoggedInUser();
    if (!mounted) return;
    setState(() {
      _loggedIn = user != null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Center(child: CircularProgressIndicator(color: Colors.red)),
        ),
      );
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.red,
        colorScheme: const ColorScheme.dark(
          primary: Colors.red,
          secondary: Colors.red,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.grey,
          foregroundColor: Colors.white,
        ),
      ),
      routes: {
        '/inscription': (context) => const Inscription(),
        '/exercices': (context) => const Exercices_layout(),
        '/home': (context) => const Home(),
        '/login': (context) => const Login(),
        '/profil': (context) => const Profil(),
        '/food': (context) => const Food(),
        '/dashboard': (context) => const Dashboard(),
        '/calendar': (context) => const CalendarScreen(),
        '/body-measurements': (context) => const BodyMeasurementsScreen(),
        '/workout': (context) => const Workout(),
      },
      home: _loggedIn ? const Dashboard() : const Login(),
    );
  }
}
