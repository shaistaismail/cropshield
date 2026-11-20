import 'package:flutter/material.dart';

class ConfidenceChip extends StatelessWidget {
  final double confidence; // 0-100
  const ConfidenceChip({super.key, required this.confidence});

  static const double _radius = 12;

  double get _value => confidence.clamp(0, 100).toDouble();

  List<Color> get _colors {
    if (_value >= 80) {
      return const [Color(0xFF3DBE54), Color(0xFF0F6B20)]; // hara
    } else if (_value >= 50) {
      return const [Color(0xFFFFB74D), Color(0xFFEF6C00)]; // narangi
    }
    return const [Color(0xFFEF5350), Color(0xFFB71C1C)]; // laal
  }

  IconData get _icon {
    if (_value >= 80) return Icons.verified_rounded;
    if (_value >= 50) return Icons.priority_high_rounded;
    return Icons.warning_amber_rounded;
  }

  String get _level {
    if (_value >= 80) return 'High';
    if (_value >= 50) return 'Medium';
    return 'Low';
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    final radius = BorderRadius.circular(_radius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.38),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 7, 14, 7),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: radius,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              // Upar se naram shine
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.22),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.6],
                    ),
                  ),
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ring(),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_value.round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        'Confidence · $_level',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Icon ke gird confidence ka progress ring
  Widget _ring() {
    return SizedBox(
      height: 34,
      width: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.12),
            ),
          ),
          SizedBox(
            height: 34,
            width: 34,
            child: CircularProgressIndicator(
              value: _value / 100,
              strokeWidth: 3,
              strokeCap: StrokeCap.round,
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.28),
            ),
          ),
          Icon(_icon, color: Colors.white, size: 16),
        ],
      ),
    );
  }
}