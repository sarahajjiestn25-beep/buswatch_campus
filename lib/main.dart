
import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/add_report_screen.dart';

void main() {
  runApp(const BusWatchApp());
}

class BusWatchApp extends StatelessWidget {
  const BusWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BusWatch Campus',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1565C0),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/signaler': (context) => const AddReportScreen(),
      },
    );
  }
}
