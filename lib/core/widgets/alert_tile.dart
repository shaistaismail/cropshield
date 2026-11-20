import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../data/models/alert_model.dart';
import '../constant/app_color.dart';
import '../utils/date_formater.dart';

class AlertTile extends StatelessWidget {
  final AlertModel alert;
  const AlertTile({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon, String label) =
    switch (alert.type) {
      'disease' => (
      AppColors.dangerLight,
      AppColors.danger,
      Icons.warning_rounded,
      'Disease Alert'
      ),
      'weather' => (
      AppColors.infoLight,
      AppColors.info,
      Icons.cloud,
      'Weather Alert'
      ),
      _ => (
      AppColors.primaryLight,
      AppColors.primary,
      Icons.eco,
      'Tip of the Day'
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration:
      BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title.isEmpty ? label : alert.title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(alert.message),
                if (alert.createdAt != null) ...[
                  const SizedBox(height: 4),
                  Text(DateFormatter.timeAgo(alert.createdAt!),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textGrey)),
                ],
              ],
            ),
          ),
          if (alert.imageUrl.isNotEmpty) ...[
            const SizedBox(width: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: alert.imageUrl,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => const SizedBox(width: 56),
              ),
            ),
          ],
        ],
      ),
    );
  }
}