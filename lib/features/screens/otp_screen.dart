import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../core/constant/app_color.dart';
import '../../core/utils/validater.dart';
import '../providers/auth_provider.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _phone = TextEditingController(text: '+92');
  final _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<AuthProvider>().resetOtp());
  }

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(m),
      backgroundColor: Colors.red.shade700,
    ),
  );

  Future<void> _send() async {
    final err = Validators.phone(_phone.text);
    if (err != null) return _toast(err);
    final auth = context.read<AuthProvider>();
    await auth.sendOtp(_phone.text);
    if (auth.error != null) _toast(auth.error!);
  }

  Future<void> _verify() async {
    final err = Validators.otp(_code.text);
    if (err != null) return _toast(err);
    final auth = context.read<AuthProvider>();
    final ok = await auth.verifyOtp(_code.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (_) => false);
    } else {
      _toast(auth.error ?? 'Invalid code');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Phone Verification',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // 1. Background Greenery & Leaf Movement Pattern
          Positioned.fill(
            child: CustomPaint(
              painter: GreeneryBackgroundPainter(),
            ),
          ),

          // Subtle Watermark Leaf Icons scattered in background
          Positioned(
            top: 100,
            left: 30,
            child: Icon(Icons.eco, color: Colors.white.withValues(alpha: 0.12), size: 52),
          ),
          Positioned(
            top: 180,
            right: 40,
            child: Icon(Icons.spa, color: Colors.white.withValues(alpha: 0.1), size: 60),
          ),
          Positioned(
            bottom: 100,
            left: 50,
            child: Icon(Icons.phone_android, color: Colors.white.withValues(alpha: 0.1), size: 44),
          ),

          // 2. Main Content Wrapper
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // App Logo Container with glow/shadow
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
                      ),
                      child: const Icon(
                        Icons.sms_outlined,
                        size: 54,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // App Title & Tagline
                    const Text(
                      'CropShield',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Fast & Secure Authentication',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Transparent Glassmorphism Form Card
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12), // Transparent Greenery Glass effect
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!auth.codeSent) ...[
                            const Text(
                              'Enter Phone Number',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'We will send a verification code via SMS',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Phone Field
                            TextField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                hintText: '+923001234567',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                                prefixIcon: const Icon(Icons.phone, color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.08),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Colors.white, width: 1.5),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),

                            // Send OTP Button
                            ElevatedButton(
                              onPressed: auth.isLoading ? null : _send,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 2,
                              ),
                              child: auth.isLoading
                                  ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                                  : const Text(
                                'Send OTP',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ] else ...[
                            Text(
                              'Code bheja gaya: ${_phone.text}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Please enter the 6-digit verification code',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // OTP Code Field
                            TextField(
                              controller: _code,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              style: const TextStyle(color: Colors.white, letterSpacing: 4),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                hintText: '123456',
                                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6), letterSpacing: 1),
                                prefixIcon: const Icon(Icons.sms, color: Colors.white70),
                                counterText: '',
                                filled: true,
                                fillColor: Colors.white.withValues(alpha: 0.08),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Colors.white, width: 1.5),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),

                            // Verify Button
                            ElevatedButton(
                              onPressed: auth.isLoading ? null : _verify,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 2,
                              ),
                              child: auth.isLoading
                                  ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                                  : const Text(
                                'Verify',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Change Number Button
                            TextButton(
                              onPressed: auth.resetOtp,
                              child: const Text(
                                'Number badlein',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom Painter for Background Greenery Waves & Leaf Movement Effects
class GreeneryBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final paint2 = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Organic waving field lines simulating breeze through crops
    final path1 = Path()
      ..moveTo(-20, size.height * 0.15)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.05, size.width + 20, size.height * 0.25);

    final path2 = Path()
      ..moveTo(-20, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.6, size.height * 0.35, size.width + 20, size.height * 0.55);

    final path3 = Path()
      ..moveTo(-20, size.height * 0.8)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.7, size.width + 20, size.height * 0.9);

    canvas.drawPath(path1, paint1);
    canvas.drawPath(path2, paint2);
    canvas.drawPath(path3, paint1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}