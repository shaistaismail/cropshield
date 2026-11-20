import 'package:flutter/material.dart';

import '../../features/screens/add_form_screen.dart';
import '../../features/screens/expert_home_screen.dart';
import '../../features/screens/expert_list_screen.dart';
import '../../features/screens/guidence_screen.dart';
import '../../features/screens/login_screen.dart';
import '../../features/screens/main_shell.dart';
import '../../features/screens/my_form_screen.dart';
import '../../features/screens/otp_screen.dart';
import '../../features/screens/register_screen.dart';
import '../../features/screens/report_detailse_screen.dart';
import '../../features/screens/report_list_screen.dart';
import '../../features/screens/result_screen.dart';
import '../../features/screens/scanner_screen.dart';
import '../../features/screens/setting_screen.dart';
import '../../features/screens/splash_screen.dart';
import '../../features/screens/weather_screen.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const otp = '/otp';
  static const main = '/main';
  static const scanner = '/scanner';
  static const result = '/result';
  static const guidance = '/guidance';
  static const myFarms = '/my-farms';
  static const addFarm = '/add-farm';
  static const experts = '/experts';
  static const expertHome = '/expert-home';
  static const reports = '/reports';
  static const reportDetail = '/report-detail';
  static const settings = '/settings';
  static const weather = '/weather';

  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    otp: (_) => const OtpScreen(),
    main: (_) => const MainShell(),
    scanner: (_) => const ScannerScreen(),
    result: (_) => const ResultScreen(),
    guidance: (_) => const GuidanceScreen(),
    myFarms: (_) => const MyFarmsScreen(),
    addFarm: (_) => const AddFarmScreen(),
    experts: (_) => const ExpertListScreen(),
    expertHome: (_) => const ExpertHomeScreen(),
    reports: (_) => const ReportsListScreen(),
    reportDetail: (_) => const ReportDetailScreen(),
    settings: (_) => const SettingsScreen(),
    weather: (_) => const WeatherScreen(),
  };
}