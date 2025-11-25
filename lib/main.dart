import 'package:flutter/material.dart';
import 'package:nagpal_b2b_app/BottomNavBar.dart';
import 'package:nagpal_b2b_app/pages/HomeScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nagpal_b2b_app/pages/LoginScreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget _defaultHome = const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString("user_id");

    setState(() {
      if (userId != null && userId.isNotEmpty) {
        _defaultHome = Bottomnavbar(); // logged in → go to Bottom Nav
      } else {
        _defaultHome = const LoginScreen(); // not logged in → login screen
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorObservers: [routeObserver],
      debugShowCheckedModeBanner: false,
      home: _defaultHome,
    );
  }
}
