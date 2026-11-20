import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../core/constant/app_color.dart';
import '../../core/widgets/crop_health_card.dart';
import '../../core/widgets/quick_action_grid.dart';
import '../../core/widgets/stats_row.dart';
import '../../core/widgets/user_avater.dart';
import '../providers/alert_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/home_provider.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenAlerts;
  const HomeScreen({super.key, required this.onOpenAlerts});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leafAnim;

  @override
  void initState() {
    super.initState();

    _leafAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().uid;
      if (uid.isNotEmpty) {
        context.read<HomeProvider>().init(uid);
      }
    });
  }

  @override
  void dispose() {
    _leafAnim.dispose();
    super.dispose();
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  IconData get _greetingIcon {
    final h = DateTime.now().hour;
    if (h < 12) return Icons.wb_twilight;
    if (h < 17) return Icons.wb_sunny_rounded;
    return Icons.nights_stay_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final home = context.watch<HomeProvider>();
    final unread = context.watch<AlertProvider>().unreadCount;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: Stack(
        children: [
          // ===== Layer 1: Poori screen ka scrollable content =====
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ===== 1. Header + overlapping Crop Health card =====
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _header(context, topPadding, auth, unread),

                    // Overlapping Crop Health Card
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: -100,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: CropHealthCard(
                          percent: home.healthPercent,
                          label: home.healthLabel,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 120),

                // ===== 2. Main body =====
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      QuickActionGrid(
                        actions: [
                          QuickAction(
                            Icons.camera_alt,
                            'Scan Disease',
                                () => Navigator.pushNamed(
                                context, AppRoutes.scanner),
                          ),
                          QuickAction(
                            Icons.agriculture,
                            'My Farms',
                                () => Navigator.pushNamed(
                                context, AppRoutes.myFarms),
                          ),
                          QuickAction(
                            Icons.support_agent,
                            'Expert Advice',
                                () => Navigator.pushNamed(
                                context, AppRoutes.experts),
                          ),
                          QuickAction(
                            Icons.wb_cloudy,
                            'Weather Alert',
                                () => Navigator.pushNamed(
                                context, AppRoutes.weather),
                          ),
                        ],
                      ),

                      const SizedBox(height: 50),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Quick Stats',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pushNamed(
                                context, AppRoutes.myFarms),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(50, 30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Row(
                              children: [
                                Text(
                                  'View All',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward,
                                    size: 15, color: AppColors.primary),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      StatsRow(
                        farms: home.farms,
                        reports: home.reports,
                        experts: home.experts,
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ===== Layer 2: Poori screen par hare patte (neeche se upar) =====
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: FloatingLeavesPainter(
                    _leafAnim,
                    color: const Color(0xFF2EAD3F),
                    veinColor: const Color(0xFF0B5A1A),
                    count: 18,
                    seed: 50,
                    alphaScale: 0.9,
                    clipBottomCorners: false,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  //  Header
  // ------------------------------------------------------------------
  Widget _header(
      BuildContext context, double topPadding, AuthProvider auth, int unread) {
    final user = auth.user;
    final name = auth.displayName;
    final city = (user?.city ?? '').trim();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 80),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2EAD3F), AppColors.primary, Color(0xFF0B5A1A)],
          stops: [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x401B8A2E),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background: gol design + hawa ki lakeeren
          Positioned.fill(
            child: ClipRRect(
              child: CustomPaint(painter: WindyPlantsPainter()),
            ),
          ),

          // Header ke andar safed patte (neeche se upar)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: FloatingLeavesPainter(_leafAnim)),
              ),
            ),
          ),

          Positioned(
            top: 6,
            right: 70,
            child: Icon(Icons.eco,
                color: Colors.white.withValues(alpha: 0.10), size: 40),
          ),
          Positioned(
            bottom: 4,
            left: 6,
            child: Icon(Icons.spa,
                color: Colors.white.withValues(alpha: 0.08), size: 46),
          ),
          Positioned(
            top: 70,
            left: MediaQuery.of(context).size.width * 0.5,
            child: Icon(Icons.grass,
                color: Colors.white.withValues(alpha: 0.08), size: 32),
          ),

          // Content
          Column(
            children: [
              _topBar(unread),
              const SizedBox(height: 20),
              _welcomeCard(name, user?.photoUrl ?? '', city),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topBar(int unread) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.shield, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 9),
            const Text(
              'CropShield',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),

        // Notification bell + badge
        InkWell(
          onTap: widget.onOpenAlerts,
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border:
                  Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.notifications_rounded,
                    color: Colors.white, size: 22),
              ),
              if (unread > 0)
                Positioned(
                  top: -3,
                  right: -3,
                  child: Container(
                    constraints:
                    const BoxConstraints(minWidth: 18, minHeight: 18),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE53935),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        unread > 9 ? '9+' : '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Glass welcome card: photo + welcome text + naam + shehar
  Widget _welcomeCard(String name, String photoUrl, String city) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.26),
            Colors.white.withValues(alpha: 0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // ---- Profile picture (ring + glow + online dot) ----
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Color(0xFFB9F6C3)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.35),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: UserAvatar(
                  photoUrl: photoUrl,
                  name: name,
                  radius: 32,
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  height: 15,
                  width: 15,
                  decoration: BoxDecoration(
                    color: const Color(0xFF69F07A),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),

          // ---- Welcome text + naam ----
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_greetingIcon,
                        size: 15, color: const Color(0xFFFFF59D)),
                    const SizedBox(width: 5),
                    Text(
                      _greeting,
                      style: const TextStyle(
                        color: Color(0xFFFFF59D),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Text(
                  'Welcome back,',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (city.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on,
                                size: 12, color: Colors.white),
                            const SizedBox(width: 3),
                            Text(
                              city,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    const Flexible(
                      child: Text(
                        "Let's keep your crops healthy!",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Header ke background mein: gol design aur hawa ki lakeeren
class WindyPlantsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Naram gol design
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.12),
      size.height * 0.42,
      Paint()..color = Colors.white.withValues(alpha: 0.06),
    );
    canvas.drawCircle(
      Offset(size.width * 0.05, size.height * 0.85),
      size.height * 0.34,
      Paint()..color = Colors.white.withValues(alpha: 0.05),
    );

    // Hawa ki lakeeren
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final path1 = Path()
      ..moveTo(-20, size.height * 0.25)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.05,
          size.width * 0.75, size.height * 0.45)
      ..quadraticBezierTo(size.width * 0.9, size.height * 0.6,
          size.width + 20, size.height * 0.3);

    final path2 = Path()
      ..moveTo(size.width * 0.15, size.height + 10)
      ..quadraticBezierTo(size.width * 0.5, size.height * 0.55,
          size.width * 0.85, size.height * 0.85)
      ..quadraticBezierTo(size.width * 0.95, size.height * 0.95,
          size.width + 10, size.height * 0.7);

    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Neeche se upar udte hue patte (header aur poori screen dono ke liye)
class FloatingLeavesPainter extends CustomPainter {
  final Animation<double> anim;
  final Color color;
  final Color veinColor;
  final int count;
  final int seed;
  final double alphaScale;
  final bool clipBottomCorners;

  FloatingLeavesPainter(
      this.anim, {
        this.color = Colors.white,
        this.veinColor = const Color(0xFF0B5A1A),
        this.count = 14,
        this.seed = 0,
        this.alphaScale = 1.0,
        this.clipBottomCorners = true,
      }) : super(repaint: anim);

  // Har frame mein same random value (deterministic)
  double _r(int i, int s) {
    final x = math.sin((i + seed) * 12.9898 + s * 78.233) * 43758.5453;
    return x - x.floor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Header ke gol kone ke bahar patte na dikhein
    if (clipBottomCorners) {
      canvas.clipRRect(RRect.fromRectAndCorners(
        Offset.zero & size,
        bottomLeft: const Radius.circular(32),
        bottomRight: const Radius.circular(32),
      ));
    }

    final t = anim.value;

    for (int i = 0; i < count; i++) {
      // Speed poore number (1,2,3) taake loop seamless rahe
      final speed = 1 + (i % 3);
      final progress = (_r(i, 1) + t * speed) % 1.0; // 0 = neeche, 1 = upar

      final leafSize = 7 + _r(i, 2) * 9; // 7..16
      final baseX = _r(i, 3) * size.width;
      final sway = math.sin(t * 2 * math.pi * (1 + i % 2) + i * 1.7) * 18;

      final x = baseX + sway;
      final y = size.height + 20 - progress * (size.height + 40);

      // Shuru aur aakhir mein halka fade
      final fade = math.sin(progress * math.pi).clamp(0.0, 1.0);
      final alpha = (0.10 + _r(i, 4) * 0.22) * fade * alphaScale;

      final angle = t * 2 * math.pi * (1 + i % 2) * (i.isEven ? 1 : -1) +
          _r(i, 5) * math.pi * 2;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      _drawLeaf(canvas, leafSize, alpha.clamp(0.0, 1.0));
      canvas.restore();
    }
  }

  void _drawLeaf(Canvas canvas, double s, double alpha) {
    // Patte ki shakal (do curves se)
    final path = Path()
      ..moveTo(0, -s)
      ..quadraticBezierTo(s * 0.9, -s * 0.2, 0, s)
      ..quadraticBezierTo(-s * 0.9, -s * 0.2, 0, -s)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = color.withValues(alpha: alpha),
    );

    // Beech ki naas (vein)
    canvas.drawLine(
      Offset(0, -s * 0.8),
      Offset(0, s * 0.8),
      Paint()
        ..color = veinColor.withValues(alpha: (alpha * 1.2).clamp(0.0, 1.0))
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant FloatingLeavesPainter old) => false;
}