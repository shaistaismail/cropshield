import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../data/models/disease_report_model.dart';
import '../constant/app_color.dart';

class ReportThumbnails extends StatelessWidget {
  final List<DiseaseReportModel> reports;
  const ReportThumbnails({super.key, required this.reports});

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text('Abhi koi report nahi',
            style: TextStyle(color: AppColors.textGrey)),
      );
    }
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: reports.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final r = reports[i];
          return GestureDetector(
            onTap: () => Navigator.pushNamed(context, AppRoutes.reportDetail,
                arguments: r),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: r.imageUrl.isEmpty
                  ? Container(
                  width: 90,
                  color: AppColors.primaryLight,
                  child: const Icon(Icons.eco, color: AppColors.primary))
                  : CachedNetworkImage(
                imageUrl: r.imageUrl,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) => Container(
                    width: 90,
                    color: AppColors.primaryLight,
                    child: const Icon(Icons.broken_image)),
              ),
            ),
          );
        },
      ),
    );
  }
}