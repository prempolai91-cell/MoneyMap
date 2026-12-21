import 'package:flutter/material.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/screens/app_shell.dart';
import 'package:moneymap_mobile/screens/login_screen.dart';
import 'package:moneymap_mobile/services/auth_service.dart';

void main() {
  runApp(const MoneyMapApp());
}

class MoneyMapApp extends StatefulWidget {
  const MoneyMapApp({super.key});

  @override
  State<MoneyMapApp> createState() => _MoneyMapAppState();
}

class _MoneyMapAppState extends State<MoneyMapApp> {
  final AuthController _auth = AuthController();

  @override
  void initState() {
    super.initState();
    _auth.restoreSession();
  }

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _auth,
      builder: (context, child) {
        return MaterialApp(
          title: 'MoneyMap',
          debugShowCheckedModeBanner: false,
          theme: MoneyMapTheme.lightTheme(),
          darkTheme: MoneyMapTheme.darkTheme(),
          themeMode: _auth.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: child,
        );
      },
      child: _AuthGate(auth: _auth),
    );
  }
}

class _AuthGate extends StatelessWidget {
  final AuthController auth;

  const _AuthGate({required this.auth});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        if (auth.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (auth.isAuthenticated) {
          return MoneyMapShell(auth: auth);
        }
        return LoginScreen(auth: auth);
      },
    );
  }
}
