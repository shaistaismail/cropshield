import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app_flow.dart';
import '../../core/routes/app_routes.dart';

import '../../core/services/role_service.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  /// Splash screen duration: 3 seconds.
  static const Duration _splashDuration = Duration(seconds: 3);

  late final AnimationController _progress; // countdown + bar
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _progress = AnimationController(vsync: this, duration: _splashDuration);

    _start();
  }

  Future<void> _start() async {
    // Countdown chalta rahe, Firebase background mein login restore kare
    try {
      await _progress.forward(from: 0);
      _goNext();
    } catch (_) {
      // controller dispose ho gaya to ignore
    }
  }

  /// Firebase ko saved login restore karne ka mauqa deta hai
  Future<User?> _restoreUser() async {
    try {
      return await FirebaseAuth.instance
          .authStateChanges()
          .first
          .timeout(
        const Duration(seconds: 4),
        onTimeout: () => FirebaseAuth.instance.currentUser,
      );
    } catch (_) {
      return FirebaseAuth.instance.currentUser;
    }
  }

  /// Navigation logic:
  /// 1. User login hai            -> seedha Home (role ke mutabiq)
  /// 2. Account pehle bana chuka  -> Login screen
  /// 3. Bilkul naya user          -> Create Account (Signup) screen
  Future<void> _goNext() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    _progress.stop();

    final auth = context.read<AuthProvider>();
    final user = await _restoreUser();
    if (!mounted) return;

    // 1. Login hai -> profile load kar ke seedha Home
    if (user != null && !user.isAnonymous) {
      try {
        await auth.loadUser().timeout(const Duration(seconds: 5));
      } catch (_) {
        // internet slow ho tab bhi Home khul jaye
      }
      await AppFlow.markAccountCreated();
      if (!mounted) return;
      await RoleService.goHome(context);
      return;
    }

    // 2 / 3. Login nahi hai
    final hasAccount = await AppFlow.hasAccount();
    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      hasAccount ? AppRoutes.login : AppRoutes.register,
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  String _format(Duration d) {
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '00:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;

        return Stack(
          children: [
            // 1. Full Screen Background Image using BoxFit.fill to stretch across the entire screen
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/image/farmer.png'),
                    fit: BoxFit.fill, // Stretches to cover the entire screen completely
                  ),
                ),
              ),
            ),

            // 2. Skip button (Instantly skips the splash and navigates)
            Positioned(
              top: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextButton(
                    onPressed: _goNext,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white70,
                      foregroundColor: const Color(0xFF14213D),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('Skip',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ),

            // 3. Countdown + progress bar at the bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: h * 0.04,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _progress,
                    builder: (_, _) {
                      final remaining = _splashDuration -
                          Duration(
                              milliseconds: (_splashDuration.inMilliseconds *
                                  _progress.value)
                                  .round());
                      final shown = Duration(
                          seconds: (remaining.inMilliseconds / 1000).ceil());
                      return Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.timer_outlined,
                                    size: 16, color: Colors.white),
                                const SizedBox(width: 6),
                                Text(
                                  _format(shown),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: [
                                      FontFeature.tabularFigures()
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: w * 0.5,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: _progress.value,
                                minHeight: 5,
                                color: Colors.white,
                                backgroundColor: Colors.white24,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}