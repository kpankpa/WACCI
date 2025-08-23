import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'config/theme.dart';
import 'config/routes.dart';
import 'views/auth/auth_wrapper.dart';
import 'utils/debug_logger.dart';

void main() async {
  DebugLogger.info('Starting WACCI app...', 'MAIN');
  WidgetsFlutterBinding.ensureInitialized();
  
  DebugLogger.firebase('Initializing Firebase...', 'MAIN');
  // Initialize Firebase with options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  DebugLogger.success('Firebase initialized successfully', 'MAIN');
  
  DebugLogger.info('Starting app with Riverpod...', 'MAIN');
  runApp(
    const ProviderScope(
      child: WacciApp(),
    ),
  );
  DebugLogger.success('App startup completed', 'MAIN');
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
