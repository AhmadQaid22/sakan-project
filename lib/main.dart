import 'package:flutter/material.dart';
import 'package:sakan_project/sakanHomePage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sakan Project',
      home: const NavigationScreen(),
    );
  }
}
