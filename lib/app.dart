// lib/app.dart
import 'package:flutter/material.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/home_screen.dart';

class App extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Turing Quest',
      theme: ThemeData(primarySwatch: Colors.indigo),
      initialRoute: '/',
      routes: {
        '/': (ctx) => const LoginScreen(),
        '/home': (ctx) => HomeScreen(),
      },
    );
  }
}
