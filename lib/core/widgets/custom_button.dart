import 'package:flutter/material.dart';
import '../constant/app_color.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool outlined;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.outlined = false,
  });

  // Modern rounded rectangular radius
  static const double _radius = 14;

  // Modern Emerald & Deep Forest Green Palette (No Plain White)
  static const Color _primaryGreen = Color(0xFF059669); // Vibrant Emerald
  static const Color _darkGreen = Color(0xFF047857);    // Deep Forest Green
  static const Color _textLight = Color(0xFFECFDF5);    // Soft Mint / Cream Text
  static const Color _borderGlow = Color(0xFF34D399);   // Subtle Mint Border

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    return outlined ? _outlinedButton() : _filledButton();
  }

  // ---------------- Filled (Rich Gradient & Modern Shadow) ----------------
  Widget _filledButton() {
    final radius = BorderRadius.circular(_radius);

    return Container(
      height: 52,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: _enabled
            ? [
          BoxShadow(
            color: _darkGreen.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: _enabled
                ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_primaryGreen, _darkGreen],
            )
                : LinearGradient(
              colors: [Colors.grey.shade600, Colors.grey.shade700],
            ),
            border: Border.all(
              color: _enabled
                  ? _borderGlow.withValues(alpha: 0.4)
                  : Colors.grey.withValues(alpha: 0.3),
              width: 1.2,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            splashColor: _textLight.withValues(alpha: 0.2),
            highlightColor: _textLight.withValues(alpha: 0.08),
            onTap: _enabled ? onPressed : null,
            child: Center(child: _content(_textLight)),
          ),
        ),
      ),
    );
  }

  // ---------------- Outlined (Sleek Modern Border) ----------------
  Widget _outlinedButton() {
    final radius = BorderRadius.circular(_radius);
    final color = _enabled ? _primaryGreen : Colors.grey;

    return SizedBox(
      height: 52,
      width: double.infinity,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            color: _enabled
                ? _primaryGreen.withValues(alpha: 0.08)
                : Colors.grey.withValues(alpha: 0.06),
            border: Border.all(color: color, width: 1.5),
          ),
          child: InkWell(
            borderRadius: radius,
            splashColor: _primaryGreen.withValues(alpha: 0.18),
            highlightColor: _primaryGreen.withValues(alpha: 0.06),
            onTap: _enabled ? onPressed : null,
            child: Center(child: _content(color)),
          ),
        ),
      ),
    );
  }

  // ---------------- Button Content (Icon, Text & Loading Indicator) ----------------
  Widget _content(Color color) {
    if (isLoading) {
      return SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 21, color: color),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}