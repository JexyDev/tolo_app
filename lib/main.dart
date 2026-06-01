import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tolo_app/providers/store_provider.dart';
import 'package:tolo_app/providers/auth_providers.dart';
import 'package:tolo_app/providers/transaction_provider.dart';

import 'package:tolo_app/screens/onboarding_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProviders()),
        ChangeNotifierProvider(create: (_) => StoreProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: const ToloApp(),
    ),
  );
}

class ToloApp extends StatelessWidget {
  const ToloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TOLO App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const OnboardingScreen(),
    );
  }
}