import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../core/constant/app_color.dart';
import '../../core/utils/validater.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController(text: 'Lahore');
  final _pass = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _city, _pass]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      name: _name.text,
      email: _email.text,
      password: _pass.text,
      phone: _phone.text,
      city: _city.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.main, (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Register failed'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Widget _field(TextEditingController c, String hint, IconData icon,
      {String? Function(String?)? validator,
        bool obscure = false,
        TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        obscureText: obscure,
        keyboardType: type,
        validator: validator,
        style: const TextStyle(color: Colors.white),
        cursorColor: Colors.white,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
          prefixIcon: Icon(icon, color: Colors.white70),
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
          errorStyle: const TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Create Account',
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
            top: 90,
            left: 25,
            child: Icon(Icons.eco, color: Colors.white.withValues(alpha: 0.12), size: 52),
          ),
          Positioned(
            top: 220,
            right: 30,
            child: Icon(Icons.spa, color: Colors.white.withValues(alpha: 0.1), size: 60),
          ),
          Positioned(
            bottom: 60,
            left: 40,
            child: Icon(Icons.agriculture, color: Colors.white.withValues(alpha: 0.1), size: 48),
          ),

          // 2. Main Content Wrapper
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // App Logo Container
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1,
                        size: 46,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // App Title & Tagline
                    const Text(
                      'CropShield',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Join our community of prosperous farmers',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),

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
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Register New Account',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Fill in details to get started',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 18),

                            _field(_name, 'Full name', Icons.person_outline,
                                validator: (v) => Validators.required(v, 'Name')),
                            _field(_email, 'Email address', Icons.email_outlined,
                                validator: Validators.email, type: TextInputType.emailAddress),
                            _field(_phone, '+923001234567', Icons.phone_outlined,
                                validator: Validators.phone, type: TextInputType.phone),
                            _field(_city, 'City', Icons.location_city,
                                validator: (v) => Validators.required(v, 'City')),
                            _field(_pass, 'Password', Icons.lock_outline,
                                validator: Validators.password, obscure: true),

                            const SizedBox(height: 10),

                            // Create Account Button (Solid White)
                            ElevatedButton(
                              onPressed: loading ? null : _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 2,
                              ),
                              child: loading
                                  ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                                  : const Text(
                                'Create Account',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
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