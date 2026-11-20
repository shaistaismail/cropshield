import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';

import 'features/providers/alert_provider.dart';
import 'features/providers/analytics_provider.dart';
import 'features/providers/auth_provider.dart';
import 'features/providers/chat_provider.dart';
import 'features/providers/form_provider.dart';
import 'features/providers/home_provider.dart';
import 'features/providers/profile_provider.dart';
import 'features/providers/report_povider.dart';
import 'features/providers/scanner_provider.dart';
import 'features/providers/weather_provider.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // NAYA: saved theme load karein (runApp se pehle)


  runApp(
    MultiProvider(
      providers: [
        // NAYA: theme manager


        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => ScannerProvider()),
        ChangeNotifierProvider(create: (_) => FarmProvider()),
        ChangeNotifierProvider(create: (_) => AlertProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: const CropShieldApp(),
    ),
  );
}