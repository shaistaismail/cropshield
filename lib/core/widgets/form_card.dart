import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../data/models/form_model.dart';
import '../constant/app_color.dart';

class FarmCard extends StatelessWidget {
  final FarmModel farm;
  final VoidCallback? onLongPress;
  final VoidCallback? onStatusTap;
  const FarmCard(
      {super.key, required this.farm, this.onLongPress, this.onStatusTap});

  IconData get _icon {
    final c = farm.crop.toLowerCase();
    if (c.contains('wheat') || c.contains('rice')) return Icons.grass;
    if (c.contains('tomato')) return Icons.local_florist;
    if (c.contains('corn') || c.contains('maize') || c.contains('sugar')) {
      return Icons.agriculture;
    }
    if (c.contains('cotton')) return Icons.cloud_queue;
    if (c.contains('potato')) return Icons.spa;
    return Icons.eco;
  }

  @override
  Widget build(BuildContext context) {
    final active = farm.status == 'Active';
    final acres = farm.acres.toStringAsFixed(farm.acres % 1 == 0 ? 0 : 1);

    return Container(
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: (active ? const Color(0xFF1B8A2E) : Colors.blueGrey)
                .withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              // 1. Asmaan + suraj + badal + pahaar + fasal
              Positioned.fill(
                child: CustomPaint(
                  painter: _FarmScenePainter(farm.crop, active),
                ),
              ),

              // 2. Halka shine (upar se naram roshni)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.22),
                        Colors.white.withValues(alpha: 0.0),
                        Colors.black.withValues(alpha: 0.06),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ),

              // 3. Glass (transparent) panel
              Positioned(
                left: 12,
                top: 12,
                bottom: 12,
                right: 104,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: InkWell(
                      onLongPress: onLongPress,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.46),
                              Colors.white.withValues(alpha: 0.22),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.65),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            _cropAvatar(active),
                            const SizedBox(width: 12),
                            Expanded(child: _info(acres)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 4. Status badge (glass)
              Positioned(
                top: 14,
                right: 12,
                child: GestureDetector(
                  onTap: onStatusTap,
                  child: _statusBadge(active),
                ),
              ),

              // 5. Long press ka hint (neeche dayen)
              if (onLongPress != null)
                Positioned(
                  bottom: 14,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6)),
                    ),
                    child: const Icon(Icons.touch_app,
                        size: 16, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cropAvatar(bool active) {
    final colors = active
        ? const [Color(0xFF3DBE54), Color(0xFF14772A)]
        : [Colors.blueGrey.shade300, Colors.blueGrey.shade600];
    return Container(
      height: 54,
      width: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.4),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(_icon, color: Colors.white, size: 28),
    );
  }

  Widget _info(String acres) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          farm.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0D2B12),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          farm.crop,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF14772A),
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            _chip(Icons.straighten, '$acres Acres'),
            const SizedBox(width: 6),
            Flexible(child: _chip(Icons.location_on, farm.city)),
          ],
        ),
      ],
    );
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: AppColors.primary),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF263238),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(bool active) {
    final color = active ? const Color(0xFF2EBF4A) : Colors.blueGrey;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 8,
                width: 8,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: active
                      ? [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.9),
                      blurRadius: 6,
                    ),
                  ]
                      : null,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                farm.status,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
//  Background: aasmaan, sooraj, badal, pahaar, plants
// ============================================================
class _FarmScenePainter extends CustomPainter {
  final String crop;
  final bool active;
  _FarmScenePainter(this.crop, this.active);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // ---- Sky ----
    final skyColors = active
        ? const [Color(0xFF5BB8EE), Color(0xFFA6DFF5), Color(0xFFE3F6DF)]
        : const [Color(0xFF9FB0B8), Color(0xFFC5D0D5), Color(0xFFE8EDEF)];
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // ---- Sun ----
    if (active) {
      final sun = Offset(w * 0.86, h * 0.40);
      canvas.drawCircle(
        sun,
        h * 0.6,
        Paint()
          ..shader = const RadialGradient(colors: [
            Color(0xCCFFF176),
            Color(0x00FFF176),
          ]).createShader(Rect.fromCircle(center: sun, radius: h * 0.6)),
      );
      canvas.drawCircle(
          sun, h * 0.15, Paint()..color = const Color(0xFFFFD54F));
      canvas.drawCircle(
          sun, h * 0.11, Paint()..color = const Color(0xFFFFEE58));
    }

    // ---- Clouds ----
    _cloud(canvas, Offset(w * 0.52, h * 0.17), h * 0.12);
    _cloud(canvas, Offset(w * 0.94, h * 0.16), h * 0.09);
    _cloud(canvas, Offset(w * 0.12, h * 0.12), h * 0.08);

    // ---- Hills ----
    final far = Path()
      ..moveTo(0, h * 0.70)
      ..quadraticBezierTo(w * 0.35, h * 0.50, w * 0.7, h * 0.68)
      ..quadraticBezierTo(w * 0.88, h * 0.75, w, h * 0.62)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        far,
        Paint()
          ..color =
          active ? const Color(0xFF9CD39F) : const Color(0xFFB0BEB2));

    final field = Path()
      ..moveTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.5, h * 0.66, w, h * 0.82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        field,
        Paint()
          ..color =
          active ? const Color(0xFF3F9F45) : const Color(0xFF879A8A));

    // ---- Plants ----
    final type = _type();
    for (int i = 0; i < 9; i++) {
      final x = w * (0.04 + i * 0.115);
      final y = h * (0.97 + (i.isEven ? 0 : -0.02));
      _plant(canvas, Offset(x, y), h * 0.34, type, i * 1.1);
    }
  }

  int _type() {
    final c = crop.toLowerCase();
    if (c.contains('tomato')) return 1;
    if (c.contains('wheat') || c.contains('rice')) return 2;
    if (c.contains('corn') || c.contains('maize') || c.contains('sugar')) {
      return 3;
    }
    return 0;
  }

  void _cloud(Canvas c, Offset o, double r) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: active ? 0.92 : 0.7);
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

  Paint get _stemPaint => Paint()
    ..color = active ? const Color(0xFF2E7D32) : const Color(0xFF6D8A6F)
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  void _leaf(Canvas c, Offset at, double len, double ang, Color col) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(ang);
    final p = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.5, -len * 0.4, len, 0)
      ..quadraticBezierTo(len * 0.5, len * 0.4, 0, 0);
    c.drawPath(p, Paint()..color = col);
    c.restore();
  }

  void _plant(Canvas c, Offset base, double h, int type, double phase) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(math.sin(phase) * 0.05);

    final light = active ? const Color(0xFF81C784) : const Color(0xFFA5B8A6);
    final dark = active ? const Color(0xFF2E9E3F) : const Color(0xFF7E9A80);

    if (type == 2) {
      // Wheat
      c.drawLine(Offset.zero, Offset(0, -h * 0.85), _stemPaint);
      final grain = Paint()
        ..color = active ? const Color(0xFFF9A825) : const Color(0xFFC9B87A);
      for (int i = 0; i < 5; i++) {
        final y = -h * 0.55 - i * h * 0.1;
        for (final s in [-1, 1]) {
          c.save();
          c.translate(s * h * 0.07, y);
          c.rotate(s * 0.5);
          c.drawOval(
              Rect.fromCenter(
                  center: Offset.zero, width: h * 0.08, height: h * 0.17),
              grain);
          c.restore();
        }
      }
    } else {
      c.drawLine(Offset.zero, Offset(0, -h), _stemPaint);
      for (int i = 0; i < 3; i++) {
        final y = -h * (0.3 + 0.25 * i);
        final len = h * (0.5 - i * 0.1);
        _leaf(c, Offset(0, y), len, -0.7, i.isEven ? dark : light);
        _leaf(c, Offset(0, y), len, math.pi + 0.7, i.isEven ? light : dark);
      }
      if (type == 1) {
        for (final f in [
          Offset(-h * 0.2, -h * 0.45),
          Offset(h * 0.2, -h * 0.65),
        ]) {
          c.drawCircle(
              f,
              h * 0.09,
              Paint()
                ..color = active
                    ? const Color(0xFFE53935)
                    : const Color(0xFFB08A8A));
        }
      }
      if (type == 3) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(h * 0.1, -h * 0.6),
                width: h * 0.12,
                height: h * 0.3),
            Radius.circular(h * 0.06),
          ),
          Paint()
            ..color =
            active ? const Color(0xFFFFCA28) : const Color(0xFFCDBF8A),
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _FarmScenePainter old) =>
      old.crop != crop || old.active != active;
}