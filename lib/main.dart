import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:digitalcomicsmanga_app/firebase_options.dart'; // Make sure this file exists in your project
import 'package:digitalcomicsmanga_app/screens/auth_wrapper.dart';

// 1. Initialize Firebase before running the app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Home Devices',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // 2. AuthWrapper handles navigation based on login status
      home: const AuthWrapper(),
    );
  }
}