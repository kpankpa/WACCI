import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'views/auth/auth_wrapper.dart';

void main() async {
  print('🚀 [MAIN] Starting WACCI app...');
  WidgetsFlutterBinding.ensureInitialized();
  
  print('🔥 [MAIN] Initializing Firebase...');
  // Initialize Firebase with options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print('✅ [MAIN] Firebase initialized successfully');
  
  print('🎯 [MAIN] Starting app with Riverpod...');
  runApp(
    const ProviderScope(
      child: WacciApp(),
    ),
  );
  print('🏁 [MAIN] App startup completed');
}

class WacciApp extends StatelessWidget {
  const WacciApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WACCI Marketplace',
      theme: AppTheme.lightTheme,
      home: const AuthWrapper(),
      onGenerateRoute: AppRoutes.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}
