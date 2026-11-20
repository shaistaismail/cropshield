import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';

class StatsRow extends StatelessWidget {
  final int farms;
  final int reports;
  final int experts;

  const StatsRow({
    super.key,
    required this.farms,
    required this.reports,
    required this.experts,
  });

  Widget _item(IconData icon, int n, String label) => Expanded(
    child: AppCard(
      hasGreenery: true,
      // Pure Sky-to-Crops Nature Gradient matching QuickActionGrid
      gradient: const LinearGradient(
        colors: [
          Color(0xFF0288D1), // Bright Sky Blue at top
          Color(0xFF1B5E20), // Rich Crop Green at bottom
        ],
        stops: [0.0, 1.0],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Stack(
        children: [
          // Shining Yellow Sun on the Top-Right Corner
          Positioned(
            top: 0,
            right: 2,
            child: Icon(
              Icons.wb_sunny_rounded,
              color: const Color(0xFFFFEE58).withValues(alpha: 0.85),
              size: 16,
            ),
          ),

          // Bottom Plant Leaves & Grass
          Positioned(
            bottom: 0,
            left: 2,
            child: Icon(
              Icons.grass,
              color: Colors.white.withValues(alpha: 0.22),
              size: 18,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 2,
            child: Icon(
              Icons.eco,
              color: Colors.white.withValues(alpha: 0.2),
              size: 16,
            ),
          ),

          // Center Content: Icon, Count & Label
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$n',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _item(Icons.agriculture, farms, 'Farms'),
        const SizedBox(width: 10),
        _item(Icons.description, reports, 'Reports'),
        const SizedBox(width: 10),
        _item(Icons.people, experts, 'Experts'),
      ],
    );
  }
}