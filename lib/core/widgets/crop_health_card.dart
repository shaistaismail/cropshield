import 'package:flutter/material.dart';
import 'app_card.dart';

class CropHealthCard extends StatelessWidget {
  final dynamic percent; // Safely accepts int, double, or String
  final String label;

  const CropHealthCard({
    super.key,
    required this.percent,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    // Safely parse percent to double avoiding any type mismatch errors
    double numericPercent = 0.0;
    if (percent is num) {
      numericPercent = (percent as num).toDouble();
    } else if (percent is String) {
      numericPercent = double.tryParse(percent) ?? 0.0;
    }

    return AppCard(
      hasGreenery: true,
      // Stunning Nature Gradient: Bright Sky Blue -> Soft Horizon -> Deep Agricultural Green
      gradient: const LinearGradient(
        colors: [
          Color(0xFF0288D1), // Rich Sky Blue
          Color(0xFF26A69A), // Horizon Teal/Atmosphere
          Color(0xFF1B5E20), // Dense Forest/Crop Green
        ],
        stops: [0.0, 0.45, 1.0],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      // Spacious padding for a clean and balanced look
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Stack(
        children: [
          // Subtle Watermark Plant/Leaf motifs inside the card for rich nature feel
          Positioned(
            right: -10,
            bottom: -15,
            child: Icon(
              Icons.eco,
              size: 80,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          // Main Row Content
          Row(
            children: [
              // Circular Progress Indicator with White & Transparent accents
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 70,
                    height: 70,
                    child: CircularProgressIndicator(
                      value: numericPercent / 100,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 6.5,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Text(
                    '${numericPercent.toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),

              // Health Status Text Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Crop Health Status',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label.isNotEmpty ? label : 'Good',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'All systems optimal & monitored',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}