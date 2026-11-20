import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/custom_button.dart';

import '../../core/constant/app_color.dart';
import '../../core/constant/app_string.dart';
import '../../core/widgets/confidence_chip.dart';
import '../../core/widgets/symtomps_list.dart';
import '../providers/auth_provider.dart';
import '../providers/scanner_provider.dart';


class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  Future<void> _save(BuildContext context) async {
    final uid = context.read<AuthProvider>().uid;
    final p = context.read<ScannerProvider>();
    final ok = await p.saveReport(uid);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Report save ho gayi' : (p.error ?? 'Error'))));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScannerProvider>();
    final r = p.result;
    if (r == null) {
      return const Scaffold(body: Center(child: Text('Koi result nahi')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: r.localPath.isNotEmpty
                      ? Image.file(File(r.localPath),
                      width: 90, height: 90, fit: BoxFit.cover)
                      : const SizedBox(width: 90, height: 90),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.isHealthy ? 'Healthy' : 'Possible Disease',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textGrey)),
                      Text(r.disease,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      Text('(${r.crop})'),
                      const SizedBox(height: 6),
                      ConfidenceChip(confidence: r.confidence),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
            child: Row(
              children: const [
                Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                SizedBox(width: 10),
                Expanded(child: Text(AppStrings.aiDisclaimer)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CustomButton(
            text: p.saved ? 'Saved ✓' : 'Save Report',
            icon: Icons.file_download_outlined,
            isLoading: p.isSaving,
            onPressed: p.saved ? null : () => _save(context),
          ),
          const SizedBox(height: 10),
          CustomButton(
            text: 'Treatment Guide',
            icon: Icons.medical_services_outlined,
            outlined: true,
            onPressed: () => Navigator.pushNamed(context, AppRoutes.guidance),
          ),
        ],
      ),
    );
  }
}