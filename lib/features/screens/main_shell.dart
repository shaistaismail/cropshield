import 'package:crop_shield/features/screens/profile_screen.dart';
import 'package:crop_shield/features/screens/report_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/routes/app_routes.dart';

import '../../core/widgets/bottom_nav_bar.dart';

import '../providers/alert_provider.dart';
import '../providers/auth_provider.dart';
import 'alert_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final city = context.read<AuthProvider>().user?.city ?? '';
      context.read<AlertProvider>().init(city);
    });
  }

  void _setTab(int i) {
    setState(() => _index = i);
    if (i == 3) context.read<AlertProvider>().markSeen();
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<AlertProvider>().unreadCount;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onOpenAlerts: () => _setTab(3)),
          const ReportsListScreen(embedded: true),
          const SizedBox.shrink(), // index 2 = scan button
          const AlertsScreen(embedded: true),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _index,
        alertCount: _index == 3 ? 0 : unread,
        onTap: _setTab,
        onScanTap: () => Navigator.pushNamed(context, AppRoutes.scanner),
      ),
    );
  }
}