import 'package:flutter/material.dart';

import '../constant/app_color.dart';

class BottomNav extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onScanTap;
  final int alertCount;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onScanTap,
    this.alertCount = 0,
  });

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  // ---- Design ke numbers ----
  static const double _barHeight = 70;
  static const double _lift = 32; // camera button bar se kitna upar uthega
  static const double _btnSize = 58;

  // Bar ka rang (pink chahiye to yahan badlein)
  static const List<Color> _barColors = [
    Color(0xFFFFFFFF),
    Color(0xFFE9F7EB),
  ];

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: SizedBox(
          height: _barHeight + _lift,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1) Curved bar + items
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _barHeight,
                child: CustomPaint(
                  painter: _NotchedBarPainter(_barColors),
                  child: Row(
                    children: [
                      Expanded(child: _item(Icons.home_rounded, 'Home', 0)),
                      Expanded(
                          child: _item(
                              Icons.description_outlined, 'Reports', 1)),
                      // Beech ki jagah (camera button ke liye)
                      const Expanded(child: _ScanLabel()),
                      Expanded(
                        child: _item(Icons.notifications_none_rounded,
                            'Alerts', 3,
                            badge: widget.alertCount),
                      ),
                      Expanded(
                          child: _item(
                              Icons.person_outline_rounded, 'Profile', 4)),
                    ],
                  ),
                ),
              ),

              // 2) Camera button (curve ke andar)
              Positioned(
                top: 3,
                left: 0,
                right: 0,
                child: Center(child: _scanButton()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Normal item ----------
  Widget _item(IconData icon, String label, int index, {int badge = 0}) {
    final selected = widget.currentIndex == index;
    final color =
    selected ? const Color(0xFF1E8E32) : const Color(0xFF7FA886);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.onTap(index),
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon + selected circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: selected
                    ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE6F7E8), Color(0xFFBFE7C4)],
                )
                    : null,
                boxShadow: selected
                    ? const [
                  BoxShadow(
                    color: Color(0x331B8A2E),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ]
                    : null,
              ),
              child: TweenAnimationBuilder<double>(
                key: ValueKey(selected),
                tween: Tween(begin: selected ? 0.7 : 1.0, end: 1.0),
                duration: const Duration(milliseconds: 380),
                curve: Curves.elasticOut,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Center(
                  child: Badge(
                    isLabelVisible: badge > 0,
                    backgroundColor: const Color(0xFFE53935),
                    label: Text('$badge',
                        style: const TextStyle(
                            fontSize: 10, color: Colors.white)),
                    child: Icon(icon, color: color, size: selected ? 25 : 23),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? AppColors.primary : const Color(0xFF8FB097),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Scan button (curve ke andar) ----------
  Widget _scanButton() {
    return GestureDetector(
      onTap: widget.onScanTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) {
          final glow = 6 + _pulse.value * 10;
          return Container(
            // Safed ring (curve se alag dikhane ke liye)
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.30),
                  blurRadius: 10 + glow,
                  spreadRadius: _pulse.value * 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Container(
              height: _btnSize,
              width: _btnSize,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3DBE54), Color(0xFF0F6B20)],
                ),
              ),
              child: child,
            ),
          );
        },
        child: const Icon(Icons.camera_alt_rounded,
            color: Colors.white, size: 28),
      ),
    );
  }
}

/// Beech wale slot mein "Scan" ka chhota label
class _ScanLabel extends StatelessWidget {
  const _ScanLabel();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: 9),
        child: Text(
          'Scan',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

// =====================================================================
//  Bar ka shape: beech mein smooth curve (notch) wala
// =====================================================================
class _NotchedBarPainter extends CustomPainter {
  final List<Color> colors;
  _NotchedBarPainter(this.colors);

  static const double _corner = 30; // bar ke kone
  static const double _notchRadius = 40; // curve ki chaudai ka aadha
  static const double _notchDepth = 38; // curve kitna gehra

  Path _path(Size s) {
    final cx = s.width / 2;
    final r = _corner;
    final nr = _notchRadius;
    final d = _notchDepth;

    final p = Path()
      ..moveTo(r, 0)
      ..lineTo(cx - nr - 16, 0)
    // neeche curve mein utarna
      ..cubicTo(cx - nr + 8, 0, cx - nr + 6, d, cx, d)
    // dosri taraf se wapas upar
      ..cubicTo(cx + nr - 6, d, cx + nr - 8, 0, cx + nr + 16, 0)
      ..lineTo(s.width - r, 0)
      ..arcToPoint(Offset(s.width, r), radius: Radius.circular(r))
      ..lineTo(s.width, s.height - r)
      ..arcToPoint(Offset(s.width - r, s.height), radius: Radius.circular(r))
      ..lineTo(r, s.height)
      ..arcToPoint(Offset(0, s.height - r), radius: Radius.circular(r))
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _path(size);

    // Naram hari shadow
    canvas.drawPath(
      path.shift(const Offset(0, 6)),
      Paint()
        ..color = const Color(0xFF1B8A2E).withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    // Bar ka rang (gradient)
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(Offset.zero & size),
    );

    // Halki border
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF2EAD3F).withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(covariant _NotchedBarPainter old) => old.colors != colors;
}