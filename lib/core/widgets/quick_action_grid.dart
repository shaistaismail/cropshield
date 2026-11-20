import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';

class QuickAction {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  QuickAction(this.icon, this.label, this.onTap);
}

class QuickActionGrid extends StatelessWidget {
  final List<QuickAction> actions;
  const QuickActionGrid({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.55,
      children: actions.map((a) => QuickActionCard(action: a)).toList(),
    );
  }
}

class QuickActionCard extends StatelessWidget {
  final QuickAction action;
  const QuickActionCard({super.key, required this.action});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: action.onTap,
      hasGreenery: true,
      // Pure Sky-to-Crops Nature Gradient (Sky blue transitioning into deep farm green)
      gradient: const LinearGradient(
        colors: [
          Color(0xFF0288D1), // Bright Sky Blue at top
          Color(0xFF1B5E20), // Rich Crop Green at bottom
        ],
        stops: [0.0, 1.0],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Stack(
        children: [
          // Shining Sun on the Top-Right Corner of the Sky
          Positioned(
            top: 4,
            right: 6,
            child: Row(
              children: [
                Icon(
                  Icons.wb_sunny_rounded,
                  color: const Color(0xFFFFEE58).withValues(alpha: 0.85), // Warm Sun Yellow
                  size: 22,
                ),
              ],
            ),
          ),

          // Bottom Plant Leaves & Grass (Crops representation)
          Positioned(
            bottom: 4,
            left: 6,
            child: Icon(
              Icons.grass,
              color: Colors.white.withValues(alpha: 0.22),
              size: 22,
            ),
          ),
          Positioned(
            bottom: 4,
            right: 6,
            child: Icon(
              Icons.eco,
              color: Colors.white.withValues(alpha: 0.2),
              size: 20,
            ),
          ),

          // Center Content: Icon & Label with high contrast
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    action.icon,
                    size: 26,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  action.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}