import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';

import '../../../core/widgets/custom_button.dart';
import '../../../data/models/disease_report_model.dart';
import '../../core/constant/app_color.dart';
import '../../core/constant/app_string.dart';
import '../../core/utils/date_formater.dart';
import '../../core/widgets/confidence_chip.dart';
import '../../core/widgets/symtomps_list.dart';
import '../providers/report_povider.dart';


class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({super.key});

  Future<void> _delete(BuildContext context, DiseaseReportModel r) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Report delete karein?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete',
                  style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final ok = await context.read<ReportProvider>().delete(r);
    if (ok && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final r =
    ModalRoute.of(context)!.settings.arguments as DiseaseReportModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Report Detail')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (r.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: r.imageUrl,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, _) => const SizedBox(
                    height: 220,
                    child: Center(child: CircularProgressIndicator())),
                errorWidget: (_, _, _) => const SizedBox(
                    height: 220, child: Icon(Icons.broken_image, size: 50)),
              ),
            ),
          const SizedBox(height: 16),
          Text(r.disease,
              style:
              const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text('${r.crop}'
              '${r.createdAt != null ? '  •  ${DateFormatter.date(r.createdAt!)}' : ''}',
              style: const TextStyle(color: AppColors.textGrey)),
          const SizedBox(height: 8),
          Align(
              alignment: Alignment.centerLeft,
              child: ConfidenceChip(confidence: r.confidence)),
          const SizedBox(height: 18),
          SymptomList(title: 'Symptoms:', items: r.symptoms),
          const SizedBox(height: 16),
          SymptomList(title: 'Prevention & Treatment:', items: r.treatments),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warningLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                SizedBox(width: 10),
                Expanded(child: Text(AppStrings.aiDisclaimer)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CustomButton(
            text: 'Contact Expert',
            icon: Icons.support_agent,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.experts),
          ),
          const SizedBox(height: 10),
          CustomButton(
            text: 'Delete Report',
            icon: Icons.delete_outline,
            outlined: true,
            onPressed: () => _delete(context, r),
          ),
        ],
      ),
    );
  }
}