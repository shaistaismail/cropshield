import 'package:flutter/material.dart';

import '../constant/app_color.dart';

class TreatmentTile extends StatelessWidget {
  final String text;
  const TreatmentTile({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}