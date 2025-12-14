import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:coloc_app/providers/auth_provider.dart';
import 'package:coloc_app/providers/theme_provider.dart';
import 'package:coloc_app/views/auth/login_screen.dart';
import 'package:coloc_app/views/home/home_screen.dart';
import 'package:coloc_app/views/dev/init_database_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase only if not already initialized
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      print('✅ Firebase initialized successfully');
    }
  } catch (e) {
    // Firebase already initialized, ignore error
    print('Firebase initialization note: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          print('🏗️ Creating AuthProvider...');
          return AuthProvider()..init();
        }),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Coloc\'App',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              primarySwatch: Colors.deepPurple,
              useMaterial3: true,
              brightness: Brightness.light,
            ),
            darkTheme: ThemeData(
              primarySwatch: Colors.deepPurple,
              useMaterial3: true,
              brightness: Brightness.dark,
            ),
            themeMode:
                themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: '/',
            routes: {
              '/': (context) => const AuthWrapper(),
              '/init-db': (context) => const InitDatabaseScreen(),
              '/login': (context) => const LoginScreen(),
              '/home': (context) => const HomeScreen(),
            },
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        print('🔍 ========== AuthWrapper Rebuild ==========');
        print('   📊 isLoading: ${authProvider.isLoading}');
        print('   🔐 isAuthenticated: ${authProvider.isAuthenticated}');
        print('   👤 user email: ${authProvider.user?.email ?? "null"}');
        print('   📝 currentUser: ${authProvider.currentUser?.name ?? "null"}');
        print('============================================');

        // Still loading
        if (authProvider.isLoading) {
          print('⏳ Showing loading spinner...');
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is authenticated
        if (authProvider.isAuthenticated) {
          print('✅ User authenticated! Navigating to HomeScreen...');
          return const HomeScreen();
        }

        // User is not authenticated
        print('❌ User NOT authenticated. Showing LoginScreen...');
        return const LoginScreen();
      },
    );
  }
}
