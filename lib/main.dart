import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'theme_provider.dart';
import 'dart:developer' as developer;
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  developer.log('Firebase initializing...');
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAppCheck.instance.activate(
      androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
    );
    developer.log('Firebase initialized and App Check activated successfully.');
  } catch (e, s) {
    developer.log('Firebase initialization or App Check activation failed.', error: e, stackTrace: s);
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    developer.log('MyApp build method called.');
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Flutter Auth Demo',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const AuthWrapper(),
        );
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    developer.log('AuthWrapper build method called.');
    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        developer.log('AuthWrapper StreamBuilder rebuilds, connection state: ${snapshot.connectionState}');
        if (snapshot.hasError) {
          developer.log('Auth stream error:', error: snapshot.error);
        }
        if (snapshot.connectionState == ConnectionState.active) {
          final user = snapshot.data;
          developer.log('Auth state is active, user is: ${user?.uid}');
          return user != null ? const HomeScreen() : const LoginScreen();
        }
        developer.log('Auth state is not active, showing loading indicator.');
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
