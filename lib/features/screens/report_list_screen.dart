import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/loader.dart';
import '../../core/constant/app_color.dart';
import '../../core/utils/date_formater.dart';
import '../providers/auth_provider.dart';
import '../providers/report_povider.dart';

class ReportsListScreen extends StatefulWidget {
  final bool embedded;
  const ReportsListScreen({super.key, this.embedded = false});

  @override
  State<ReportsListScreen> createState() => _ReportsListScreenState();
}

class _ReportsListScreenState extends State<ReportsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReports();
    });
  }

  void _loadReports() {
    final uid = context.read<AuthProvider>().uid;
    if (uid.isNotEmpty) {
      context.read<ReportProvider>().init(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ReportProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5), // Soft agricultural light tint
      appBar: widget.embedded
          ? null
          : AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history_edu_rounded, color: Colors.lightGreenAccent, size: 22),
            SizedBox(width: 8),
            Text(
              'Saved Crop Reports',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
      body: p.isLoading
          ? const Center(child: Loader())
          : RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => _loadReports(),
        child: p.reports.isEmpty
            ? _buildEmptyState()
            : ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          itemCount: p.reports.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (_, i) {
            final r = p.reports[i];
            final confidence = r.confidence.round();

            return AppCard(
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.reportDetail,
                arguments: r,
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    // Leaf Photo Thumbnail with rounded corners
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: r.imageUrl.isEmpty
                          ? Container(
                        width: 70,
                        height: 70,
                        color: AppColors.primary.withValues(alpha: 0.1),
                        child: const Icon(Icons.eco_rounded,
                            color: AppColors.primary, size: 30),
                      )
                          : CachedNetworkImage(
                        imageUrl: r.imageUrl,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          width: 70,
                          height: 70,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          width: 70,
                          height: 70,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image_rounded,
                              color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Disease & Crop Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.disease,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(Icons.spa_outlined, size: 14, color: AppColors.primary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  r.crop,
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 13.5,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (r.createdAt != null)
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, size: 12, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormatter.date(r.createdAt!),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Confidence Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getConfidenceColor(confidence).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _getConfidenceColor(confidence).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        '$confidence%',
                        style: TextStyle(
                          color: _getConfidenceColor(confidence),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Beautiful empty state layout for farmers
  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.eco_outlined,
                        size: 64,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No Saved Reports Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Scan your crop leaves using the camera, analyze diseases, and save your reports here for future tracking.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Color helper based on AI confidence rating
  Color _getConfidenceColor(int confidence) {
    if (confidence >= 80) return Colors.green.shade700;
    if (confidence >= 50) return Colors.orange.shade800;
    return Colors.red.shade700;
  }
}