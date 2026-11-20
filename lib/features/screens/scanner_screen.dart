import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../core/constant/app_color.dart';
import '../../core/constant/app_string.dart';
import '../providers/scanner_provider.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => context.read<ScannerProvider>().reset());

    // Pulsing animation for the scanner frame border
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    final p = context.read<ScannerProvider>();
    final ok = await p.analyze();
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamed(context, AppRoutes.result);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(p.error ?? 'Error analyzing image'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Widget _buildPickedImage(String path) {
    if (kIsWeb) {
      return Image.network(path, fit: BoxFit.cover);
    }
    return Image.file(File(path), fit: BoxFit.cover);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScannerProvider>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1B4D3E)),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco_rounded, color: AppColors.primary, size: 22),
            SizedBox(width: 8),
            Text(
              'Crop Health Scanner',
              style: TextStyle(
                color: Color(0xFF1B4D3E),
                fontWeight: FontWeight.bold,
                fontSize: 18,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // 1. Ultra Light Soft Fresh Mint & Pastel Green Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE8F5E9), // Light Mint Green
                  Color(0xFFF1F8E9), // Very Soft Pale Green
                  Color(0xFFF9FBF9), // Almost White Pastel
                ],
              ),
            ),
          ),

          // Floating background watermark icons (Halke rang ke sath)
          Positioned(
            top: 110,
            left: 24,
            child: Icon(Icons.eco,
                color: AppColors.primary.withValues(alpha: 0.08), size: 56),
          ),
          Positioned(
            top: 280,
            right: 30,
            child: Icon(Icons.spa,
                color: AppColors.primary.withValues(alpha: 0.06), size: 68),
          ),
          Positioned(
            bottom: 220,
            left: 35,
            child: Icon(Icons.agriculture,
                color: AppColors.primary.withValues(alpha: 0.06), size: 52),
          ),

          // 2. Main Content Wrapper
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  // Quick Tip Banner for Farmers
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.green.withValues(alpha: 0.2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded,
                            color: Colors.amber, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tip: Keep the affected leaf in bright daylight for accurate disease detection.',
                            style: TextStyle(
                              color: const Color(0xFF2C5E4B),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Scanner Viewfinder Area
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B4D3E).withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: Colors.greenAccent
                                  .withValues(alpha: _pulseAnimation.value),
                              width: 2.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: child,
                        );
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Display Image or Placeholder View
                          p.image == null
                              ? InkWell(
                            onTap: () =>
                                p.pickImage(ImageSource.camera),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white
                                        .withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 50,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'Tap to capture photo\nof affected crop leaf',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Make sure the spot is clearly visible',
                                  style: TextStyle(
                                    color: Colors.white
                                        .withValues(alpha: 0.7),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          )
                              : Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildPickedImage(p.image!.path),
                              // Retake / Clear button overlay on top right of image
                              Positioned(
                                top: 16,
                                right: 16,
                                child: GestureDetector(
                                  onTap: () => p.reset(),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.black
                                          .withValues(alpha: 0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.refresh_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Corner Viewfinder Brackets
                          Positioned(
                            top: 20,
                            left: 20,
                            child: _buildCornerBorder(top: true, left: true),
                          ),
                          Positioned(
                            top: 20,
                            right: 20,
                            child: _buildCornerBorder(top: true, left: false),
                          ),
                          Positioned(
                            bottom: 20,
                            left: 20,
                            child: _buildCornerBorder(top: false, left: true),
                          ),
                          Positioned(
                            bottom: 20,
                            right: 20,
                            child: _buildCornerBorder(top: false, left: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Scan General Hint Text
                  Text(
                    AppStrings.scanHint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: const Color(0xFF2C5E4B),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Analyze Disease Button (Primary Green for light theme visibility)
                  ElevatedButton.icon(
                    onPressed: p.image == null ? null : _analyze,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                    label: p.isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Text(
                      'Analyze Disease Now',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                      AppColors.primary.withValues(alpha: 0.4),
                      disabledForegroundColor:
                      Colors.white.withValues(alpha: 0.6),
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                      shadowColor: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Choose from Gallery Button
                  OutlinedButton.icon(
                    onPressed: () => p.pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined,
                        color: AppColors.primary),
                    label: const Text(
                      'Choose from Gallery',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      side: const BorderSide(color: AppColors.primary, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCornerBorder({required bool top, required bool left}) {
    return SizedBox(
      width: 26,
      height: 26,
      child: CustomPaint(
        painter: CornerBracketPainter(top: top, left: left),
      ),
    );
  }
}

/// Painter for Scanner Viewfinder Corner Brackets
class CornerBracketPainter extends CustomPainter {
  final bool top;
  final bool left;

  CornerBracketPainter({required this.top, required this.left});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.lightGreenAccent
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final double w = size.width;
    final double h = size.height;

    if (top && left) {
      path.moveTo(0, h);
      path.lineTo(0, 0);
      path.lineTo(w, 0);
    } else if (top && !left) {
      path.moveTo(0, 0);
      path.lineTo(w, 0);
      path.lineTo(w, h);
    } else if (!top && left) {
      path.moveTo(0, 0);
      path.lineTo(0, h);
      path.lineTo(w, h);
    } else {
      path.moveTo(w, 0);
      path.lineTo(w, h);
      path.lineTo(0, h);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom Painter for Background Greenery Waves & Leaf Movement Effects
class GreeneryBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final paint2 = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    final path1 = Path()
      ..moveTo(-20, size.height * 0.15)
      ..quadraticBezierTo(
          size.width * 0.4, size.height * 0.05, size.width + 20, size.height * 0.25);

    final path2 = Path()
      ..moveTo(-20, size.height * 0.45)
      ..quadraticBezierTo(
          size.width * 0.6, size.height * 0.35, size.width + 20, size.height * 0.55);

    final path3 = Path()
      ..moveTo(-20, size.height * 0.8)
      ..quadraticBezierTo(
          size.width * 0.3, size.height * 0.7, size.width + 20, size.height * 0.9);

    canvas.drawPath(path1, paint1);
    canvas.drawPath(path2, paint2);
    canvas.drawPath(path3, paint1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}