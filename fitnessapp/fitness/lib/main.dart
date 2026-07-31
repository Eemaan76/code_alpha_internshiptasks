import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/fitness_repository.dart';
import 'screens/analytics_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/fitness_dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyCoC4FLWKAB4ArEGe4_s13OzbUULXemV-8",
          authDomain: "fitness-4b305.firebaseapp.com",
          projectId: "fitness-4b305",
          storageBucket: "fitness-4b305.firebasestorage.app",
          messagingSenderId: "773391880915",
          appId: "1:773391880915:web:e479fd3e8d1d0587f37a26",
          measurementId: "G-0NXGXV2ZZV",
        ),
      );
    }
  } catch (e) {
    print("Firebase init error: $e");
  }
  final repository = await buildFitnessRepository();
  runApp(FitnessApp(repository: repository));
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key, required this.repository});

  final FitnessRepository repository;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFFFA000),
      brightness: Brightness.dark,
      primary: const Color(0xFFFFB300),
      secondary: const Color(0xFFFF6A00),
      tertiary: const Color(0xFFFFD54F),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PulseForge Fitness',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFF070707),
        textTheme: GoogleFonts.poppinsTextTheme(),
        chipTheme: ChipThemeData(
          backgroundColor: Colors.white10,
          disabledColor: Colors.white10,
          selectedColor: const Color(0xFFFFD54F),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          labelStyle: GoogleFonts.poppins(color: Colors.white),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFF070707),
              body: Center(child: CircularProgressIndicator(color: Color(0xFFFFA000))),
            );
          }
          if (snapshot.hasData) {
            return HomeScreen(repository: repository);
          }
          return const AuthScreen();
        },
      ),
      routes: {
        '/home': (context) => HomeScreen(repository: repository),
        '/auth': (context) => const AuthScreen(),
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final FitnessRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      FitnessDashboardScreen(repository: widget.repository),
      AnalyticsScreen(repository: widget.repository),
      const ProfileScreen(),
      HistoryScreen(repository: widget.repository),
      CalendarScreen(repository: widget.repository),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF070707),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
        ),
        child: NavigationBar(
          backgroundColor: const Color(0xFF0E0E0E),
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          indicatorColor: const Color(0xFFFFA000).withValues(alpha: 0.2),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            NavigationDestination(icon: Icon(Icons.analytics_rounded), label: 'Analytics'),
            NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
            NavigationDestination(icon: Icon(Icons.history_rounded), label: 'History'),
            NavigationDestination(icon: Icon(Icons.calendar_month_rounded), label: 'Calendar'),
          ],
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        ),
      ),
    );
  }
}
