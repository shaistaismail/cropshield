import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../core/constant/app_color.dart';
import '../providers/scanner_provider.dart';

class GuidanceScreen extends StatelessWidget {
  const GuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.watch<ScannerProvider>().result;
    if (r == null) {
      return Scaffold(
        appBar: _appBar(context),
        body: const Center(child: Text('No results')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),
      appBar: _appBar(context),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  _heroImage(r.localPath, r.imageUrl),
                  const SizedBox(height: 18),

                  // Heading
                  const Text(
                    'Treatment Guide',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B1B1B),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Treatment list
                  ...r.treatments.map((t) => _treatmentRow(t)),

                  const SizedBox(height: 14),

                  // Tip box
                  _tipBox(),
                ],
              ),
            ),

            // Bottom button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.experts),
                  icon: const Icon(Icons.groups_rounded, size: 22),
                  label: const Text(
                    'Contact Expert',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: AppColors.primary.withValues(alpha: 0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- AppBar ----------
  PreferredSizeWidget _appBar(BuildContext context) => AppBar(
    backgroundColor: const Color(0xFFF4F8F4),
    elevation: 0,
    centerTitle: true,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: Color(0xFF1B1B1B)),
      onPressed: () => Navigator.pop(context),
    ),
    title: const Text(
      'Guidance',
      style: TextStyle(
        color: Color(0xFF1B1B1B),
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  // ---------- Bari photo ----------
  Widget _heroImage(String localPath, String imageUrl) {
    Widget img;
    if (localPath.isNotEmpty && File(localPath).existsSync()) {
      img = Image.file(File(localPath),
          height: 210, width: double.infinity, fit: BoxFit.cover);
    } else if (imageUrl.isNotEmpty) {
      img = CachedNetworkImage(
        imageUrl: imageUrl,
        height: 210,
        width: double.infinity,
        fit: BoxFit.cover,
        errorWidget: (_, _, _) => _placeholder(),
      );
    } else {
      img = _placeholder();
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [
          BoxShadow(
              color: Colors.black26, blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: img,
    );
  }

  Widget _placeholder() => Container(
    height: 210,
    width: double.infinity,
    color: AppColors.primaryLight,
    child: const Icon(Icons.eco, size: 70, color: AppColors.primary),
  );

  // ---------- Treatment row ----------
  Widget _treatmentRow(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 24,
            width: 24,
            decoration: const BoxDecoration(
              color: Color(0xFF2EAD3F),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 15.5,
                  color: Color(0xFF1B1B1B),
                  height: 1.25,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Tip box ----------
  Widget _tipBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F6E3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF4C2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_rounded,
                color: Color(0xFFF9A825), size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tip:',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B1B1B),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Check your crops regularly\nfor early signs of disease.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF4B5563),
                    height: 1.3,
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