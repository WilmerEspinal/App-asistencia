import 'package:flutter/material.dart';
import 'package:app_asistencia/theme.dart';
import 'package:app_asistencia/screens/login_screen.dart';
import 'package:app_asistencia/screens/attendance_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Asistencia Municipal',
      theme: AppTheme.light(),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/attendance': (context) => const AttendanceScreen(),
      },
    );  
  }
}
