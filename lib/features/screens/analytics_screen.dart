import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/loader.dart';
import '../../core/constant/app_color.dart';
import '../../core/widgets/report_thumbnail.dart';
import '../providers/analytics_provider.dart';
import '../providers/auth_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedCrop = 'All Crops';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().uid;
      if (uid.isNotEmpty) context.read<AnalyticsProvider>().init(uid);
    });
  }

  Color _getHealthColor(num percent) {
    if (percent >= 80) return const Color(0xFF16A34A);
    if (percent >= 50) return const Color(0xFFF59E0B);
    return const Color(0xFFDC2626);
  }

  String _getCropName(dynamic report) {
    try {
      return report.cropName.toString().trim();
    } catch (_) {
      try {
        return (report['cropName'] ?? report['crop'] ?? '').toString().trim();
      } catch (_) {
        return '';
      }
    }
  }

  String _getDiseaseName(dynamic report) {
    try {
      return report.diseaseName.toString().trim();
    } catch (_) {
      try {
        return (report['diseaseName'] ?? report['disease'] ?? 'Healthy').toString().trim();
      } catch (_) {
        return 'Healthy';
      }
    }
  }

  double _getHealthScore(dynamic report) {
    try {
      if (report.healthScore != null) return report.healthScore.toDouble();
    } catch (_) {}

    try {
      if (report['healthScore'] != null) return double.parse(report['healthScore'].toString());
    } catch (_) {}

    final disease = _getDiseaseName(report);
    return disease.toLowerCase() == 'healthy' ? 92.0 : 58.0;
  }

  String _getReportDateString(dynamic report) {
    try {
      final val = report.date ?? report['date'] ?? report.createdAt ?? report['createdAt'];
      if (val != null) {
        final str = val.toString();
        if (str.length >= 10) return str.substring(5, 10);
        return str;
      }
    } catch (_) {}
    return 'Scan';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AnalyticsProvider>();

    final Set<String> cropNames = {'All Crops'};
    for (var report in p.reports) {
      final name = _getCropName(report);
      if (name.isNotEmpty && name != 'Unknown') cropNames.add(name);
    }

    final filteredReports = _selectedCrop == 'All Crops'
        ? p.reports
        : p.reports
        .where((r) => _getCropName(r) == _selectedCrop)
        .toList();

    double displayPercent;
    List<double> displayValues;
    List<String> displayLabels;

    if (_selectedCrop == 'All Crops' || filteredReports.isEmpty) {
      displayPercent = (p.healthPercent).toDouble();
      displayValues = p.monthlyHealth;
      displayLabels = p.monthLabels;
    } else {
      double totalScore = 0;
      List<double> vals = [];
      List<String> lbls = [];
      for (var r in filteredReports) {
        final score = _getHealthScore(r).clamp(0.0, 100.0).toDouble();
        totalScore += score;
        vals.add(score);
        lbls.add(_getReportDateString(r));
      }
      displayPercent = totalScore / filteredReports.length;
      displayValues = vals;
      displayLabels = lbls;
    }

    final displayLabel = displayPercent >= 80
        ? 'Healthy'
        : (displayPercent >= 50 ? 'Moderate Risk' : 'Critical Action Needed');

    return Scaffold(
      backgroundColor: const Color(0xFFF2F7F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.eco_rounded, color: AppColors.primary, size: 20),
        ),
        title: const Text(
          'Crop Health Analytics',
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: p.isLoading
          ? const Loader()
          : RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          final uid = context.read<AuthProvider>().uid;
          if (uid.isNotEmpty) context.read<AnalyticsProvider>().init(uid);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            if (cropNames.length > 1) ...[
              _cropSelector(cropNames.toList()),
              const SizedBox(height: 14),
            ],
            _healthCard(displayPercent, displayLabel),
            const SizedBox(height: 16),
            _chartCard(displayValues, displayLabels),
            const SizedBox(height: 16),
            if (filteredReports.isNotEmpty) ...[
              _cropBreakdownSection(filteredReports),
              const SizedBox(height: 20),
            ],
            _reportsHeader(context),
            const SizedBox(height: 12),
            ReportThumbnails(reports: filteredReports.take(6).toList()),
          ],
        ),
      ),
    );
  }

  Widget _cropSelector(List<String> crops) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: crops.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final crop = crops[index];
          final isSelected = _selectedCrop == crop;
          return GestureDetector(
            onTap: () => setState(() => _selectedCrop = crop),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : const Color(0xFFE5E7EB),
                ),
                boxShadow: isSelected
                    ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
                    : null,
              ),
              child: Text(
                crop,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : const Color(0xFF4B5563),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _healthCard(double percentVal, String labelText) {
    final percent = percentVal.clamp(0.0, 100.0).toDouble();
    final color = _getHealthColor(percent);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            color.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.18), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            height: 100,
            width: 100,
            child: CustomPaint(
              painter: _RingPainter(percent / 100, color),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${percent.toInt()}%',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Text(
                      'HEALTH',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: color,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.spa_rounded, size: 15, color: color),
                    const SizedBox(width: 5),
                    Text(
                      _selectedCrop.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: color,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Actual Crop Health',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        labelText,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartCard(List<double> values, List<String> labels) {
    return _card(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Health Trend Analysis',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Showing $_selectedCrop performance',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _legendDot(const Color(0xFF16A34A), 'Good'),
                  const SizedBox(width: 8),
                  _legendDot(const Color(0xFFF59E0B), 'Fair'),
                  const SizedBox(width: 8),
                  _legendDot(const Color(0xFFDC2626), 'Low'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          values.isEmpty
              ? const SizedBox(
            height: 160,
            child: Center(
              child: Text(
                'Data no available',
                style: TextStyle(color: Color(0xFF6B7280)),
              ),
            ),
          )
              : SizedBox(
            height: 185,
            width: double.infinity,
            child: MultiColorHealthChart(
              values: values,
              labels: labels,
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B5563),
          ),
        ),
      ],
    );
  }

  Widget _cropBreakdownSection(List<dynamic> reports) {
    return _card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Crops Health Status',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          ...reports.take(4).map((report) {
            final String cropName = _getCropName(report);
            final String disease = _getDiseaseName(report);
            final double healthScore = _getHealthScore(report).clamp(0.0, 100.0).toDouble();
            final color = _getHealthColor(healthScore);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.grass_rounded,
                                size: 16, color: color),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cropName.isNotEmpty ? cropName : 'Unknown Crop',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              Text(
                                disease,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Text(
                        '${healthScore.toInt()}%',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: healthScore / 100,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFF3F4F6),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _reportsHeader(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text(
        'Recent Scans & Reports',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: Color(0xFF111827),
        ),
      ),
      GestureDetector(
        onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'View All →',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    ],
  );

  Widget _card({required Widget child, EdgeInsets? padding}) => Container(
    width: double.infinity,
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0C000000),
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

class MultiColorHealthChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;

  const MultiColorHealthChart({
    super.key,
    required this.values,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MultiColorChartPainter(
        values: values,
        labels: labels,
      ),
      child: Container(),
    );
  }
}

class _MultiColorChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;

  _MultiColorChartPainter({
    required this.values,
    required this.labels,
  });

  Color _pointColor(double val) {
    if (val >= 80) return const Color(0xFF16A34A);
    if (val >= 50) return const Color(0xFFF59E0B);
    return const Color(0xFFDC2626);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const double topPad = 24.0;
    const double bottomPad = 32.0;
    const double leftPad = 16.0;
    const double rightPad = 16.0;

    final double chartWidth = size.width - leftPad - rightPad;
    final double chartHeight = size.height - topPad - bottomPad;

    final gridPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = topPad + (chartHeight / 4) * i;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
    }

    final List<Offset> points = [];
    final double stepX =
    values.length > 1 ? chartWidth / (values.length - 1) : chartWidth / 2;

    for (int i = 0; i < values.length; i++) {
      final clamped = values[i].clamp(0.0, 100.0);
      final x =
      values.length > 1 ? leftPad + i * stepX : leftPad + chartWidth / 2;
      final y = topPad + chartHeight - (clamped / 100.0) * chartHeight;
      points.add(Offset(x, y));
    }

    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final midX = (p0.dx + p1.dx) / 2;
        path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      final multiGradient = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF16A34A),
          Color(0xFFF59E0B),
          Color(0xFFDC2626),
        ],
        stops: [0.2, 0.55, 0.9],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));

      final fillPath = Path.from(path)
        ..lineTo(points.last.dx, topPad + chartHeight)
        ..lineTo(points.first.dx, topPad + chartHeight)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF16A34A).withValues(alpha: 0.22),
            const Color(0xFFF59E0B).withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));

      canvas.drawPath(fillPath, fillPaint);

      final linePaint = Paint()
        ..shader = multiGradient
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(path, linePaint);
    }

    for (int i = 0; i < points.length; i++) {
      final pt = points[i];
      final val = values[i];
      final ptColor = _pointColor(val);

      canvas.drawCircle(pt, 6.5, Paint()..color = Colors.white);
      canvas.drawCircle(pt, 4.8, Paint()..color = ptColor);

      final topText = TextPainter(
        text: TextSpan(
          text: '${val.toInt()}%',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: ptColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      topText.paint(
        canvas,
        Offset(
          (pt.dx - topText.width / 2).clamp(4.0, size.width - topText.width - 4),
          pt.dy - 18,
        ),
      );

      if (i < labels.length) {
        final bottomText = TextPainter(
          text: TextSpan(
            text: labels[i],
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        bottomText.paint(
          canvas,
          Offset(pt.dx - bottomText.width / 2, topPad + chartHeight + 8),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MultiColorChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.labels != labels;
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;
  _RingPainter(this.value, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = (size.shortestSide - stroke) / 2;

    final track = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.color != color;
}