import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'firebase_options.dart';
import 'theme.dart';
import 'theme_provider.dart';
import 'services/game_service.dart';
// import 'services/economy_service.dart';
// import 'services/shop_service.dart';
import 'dart:developer' as developer;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set up error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    developer.log(
      'Flutter error caught',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  developer.log('Firebase initializing...');
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // 临时禁用 App Check 以避免请求限制和开发阶段的问题
    // await FirebaseAppCheck.instance.activate(
    //   androidProvider: kDebugMode
    //       ? AndroidProvider.debug
    //       : AndroidProvider.playIntegrity,
    // );
    developer.log('Firebase initialized successfully.');
  } catch (e, s) {
    developer.log('Firebase initialization failed.', error: e, stackTrace: s);
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => GameService()),
        // ChangeNotifierProvider(create: (_) => EconomyService()),
        // ChangeNotifierProvider(create: (_) => ShopService()),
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
        developer.log(
          'AuthWrapper StreamBuilder rebuilds, connection state: ${snapshot.connectionState}',
        );
        if (snapshot.hasError) {
          developer.log('Auth stream error:', error: snapshot.error);
        }
        if (snapshot.connectionState == ConnectionState.active) {
          final user = snapshot.data;
          developer.log('Auth state is active, user is: ${user?.uid}');
          return user != null ? const HomeScreen() : const LoginScreen();
        }

        // Enhanced loading state with better UX
        developer.log('Auth state is not active, showing loading indicator.');
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF87CEEB), Color(0xFF98FB98)],
              ),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Loading...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
