import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'features/screens/splash_screen.dart';

class CropShieldApp extends StatelessWidget {
  const CropShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CropShield',

      // Hamesha splash se shuru (web par browser ke #/login URL ko bhi ignore)
      initialRoute: AppRoutes.splash,
      onGenerateInitialRoutes: (_) => [
        MaterialPageRoute(builder: (_) => const SplashScreen()),
      ],

      // Saare routes AppRoutes.routes se
      routes: AppRoutes.routes,
    );
  }
}