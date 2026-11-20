import 'dart:math' as math;

import 'package:flutter/material.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderRadius;
  final double elevation;
  final bool hasGreenery; // Asmaan + suraj + badal + hare khet ka background
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.gradient,
    this.borderColor,
    this.borderRadius = 20,
    this.elevation = 2.0,
    this.hasGreenery = false,
    this.onTap,
  });

  static const _defaultGradient = LinearGradient(
    colors: [
      Color(0xFF0288D1), // Asmaan
      Color(0xFF26A69A), // Ufaq
      Color(0xFF1B5E20), // Fasal ka hara
    ],
    stops: [0.0, 0.45, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    final Gradient? cardGradient =
        gradient ?? (hasGreenery && color == null ? _defaultGradient : null);
    final Color? cardColor =
    cardGradient != null ? null : (color ?? Colors.white);

    // Shadow ka rang card ke rang se milta hua
    final shadowColor = hasGreenery
        ? const Color(0xFF1B8A2E).withValues(alpha: 0.30)
        : Colors.black.withValues(alpha: 0.08);

    Border? border;
    if (borderColor != null) {
      border = Border.all(color: borderColor!, width: 1.2);
    } else if (hasGreenery) {
      border = Border.all(
          color: Colors.white.withValues(alpha: 0.35), width: 1.2);
    } else {
      border = Border.all(
          color: Colors.black.withValues(alpha: 0.04), width: 1);
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: hasGreenery ? 18 : 14 + elevation,
            offset: Offset(0, hasGreenery ? 8 : 4 + elevation),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            color: cardColor,
            gradient: cardGradient,
            borderRadius: radius,
            border: border,
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            splashColor: (hasGreenery ? Colors.white : const Color(0xFF2EAD3F))
                .withValues(alpha: 0.22),
            highlightColor: (hasGreenery ? Colors.white : const Color(0xFF2EAD3F))
                .withValues(alpha: 0.08),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (hasGreenery) ...[
                  // Pura nature scene (suraj, badal, pahaar, fasal)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ClipRRect(
                        borderRadius: radius,
                        child: CustomPaint(painter: NatureCardPainter()),
                      ),
                    ),
                  ),
                  // Upar se naram shine
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.20),
                              Colors.white.withValues(alpha: 0.0),
                              Colors.black.withValues(alpha: 0.07),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                // Asli content
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Card ke andar ka nature scene: suraj ki chamak, badal, pahaar,
/// fasal ki qataar aur hawa ki lakeeren.
class NatureCardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ---- Suraj ki chamak (upar dayen) ----
    final sun = Offset(w * 0.86, h * 0.18);
    canvas.drawCircle(
      sun,
      h * 0.55,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFFFF59D).withValues(alpha: 0.55),
          const Color(0x00FFF59D),
        ]).createShader(Rect.fromCircle(center: sun, radius: h * 0.55)),
    );
    canvas.drawCircle(
        sun, h * 0.08, Paint()..color = const Color(0xFFFFF176).withValues(alpha: 0.9));

    // ---- Badal ----
    _cloud(canvas, Offset(w * 0.18, h * 0.16), h * 0.075, 0.30);
    _cloud(canvas, Offset(w * 0.62, h * 0.10), h * 0.055, 0.22);

    // ---- Hawa ki lakeeren ----
    final wind = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(-10, h * 0.30)
        ..quadraticBezierTo(w * 0.35, h * 0.12, w + 10, h * 0.38),
      wind,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.1, h * 0.52)
        ..quadraticBezierTo(w * 0.5, h * 0.40, w * 0.95, h * 0.55),
      wind,
    );

    // ---- Pahaar (door wala) ----
    final far = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.28, h * 0.62, w * 0.58, h * 0.78)
      ..quadraticBezierTo(w * 0.82, h * 0.88, w, h * 0.72)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        far, Paint()..color = const Color(0xFF66BB6A).withValues(alpha: 0.22));

    // ---- Khet (qareeb wala) ----
    final field = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.5, h * 0.76, w, h * 0.90)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        field, Paint()..color = const Color(0xFF0F6B20).withValues(alpha: 0.34));

    // ---- Fasal ki qataar (grass blades) ----
    final blade = Paint()
      ..color = Colors.white.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final count = math.max(6, (w / 18).floor());
    for (int i = 0; i < count; i++) {
      final x = w * (i + 0.5) / count;
      final base = h * (0.985 - (i.isEven ? 0 : 0.015));
      final bh = h * (0.10 + (i % 3) * 0.03);
      final lean = (i % 2 == 0 ? 1 : -1) * bh * 0.25;
      canvas.drawPath(
        Path()
          ..moveTo(x, base)
          ..quadraticBezierTo(x + lean * 0.3, base - bh * 0.6, x + lean, base - bh),
        blade,
      );
    }
  }

  void _cloud(Canvas c, Offset o, double r, double alpha) {
    final p = Paint()..color = Colors.white.withValues(alpha: alpha);
    c.drawCircle(o, r, p);
    c.drawCircle(o.translate(r * 0.9, r * 0.2), r * 0.8, p);
    c.drawCircle(o.translate(-r * 0.9, r * 0.25), r * 0.7, p);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx - r * 1.5, o.dy + r * 0.2, r * 3.2, r * 0.9),
        Radius.circular(r),
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}