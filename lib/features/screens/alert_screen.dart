import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/loader.dart';
import '../../core/constant/app_color.dart';
import '../../core/widgets/alert_tile.dart';
import '../providers/alert_provider.dart';

class AlertsScreen extends StatefulWidget {
  final bool embedded;
  const AlertsScreen({super.key, this.embedded = false});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  // all / disease / weather / tip
  String _filter = 'all';

  static const _filters = [
    ('all', 'All'),
    ('disease', 'Disease'),
    ('weather', 'Weather'),
    ('tip', 'Tips'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AlertProvider>();
    final all = p.alerts;
    final list =
    _filter == 'all' ? all : all.where((a) => a.type == _filter).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: widget.embedded
            ? null
            : IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1B1B1B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Alerts',
          style: TextStyle(
            color: Color(0xFF1B1B1B),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: p.isLoading
          ? const Loader()
          : Column(
        children: [
          _filterBar(),
          Expanded(
            child: list.isEmpty
                ? _empty()
                : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async => await Future.delayed(
                  const Duration(milliseconds: 600)),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                itemCount: list.length,
                separatorBuilder: (_, _) =>
                const SizedBox(height: 12),
                itemBuilder: (_, i) => AlertTile(alert: list[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Filter chips ----------
  Widget _filterBar() => SizedBox(
    height: 52,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      itemCount: _filters.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, i) {
        final (key, label) = _filters[i];
        final selected = _filter == key;
        return GestureDetector(
          onTap: () => setState(() => _filter = key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : const Color(0xFF4B5563),
              ),
            ),
          ),
        );
      },
    ),
  );

  // ---------- Khali state ----------
  Widget _empty() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 90,
          width: 90,
          decoration: const BoxDecoration(
            color: Color(0xFFDFF5E1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.notifications_none_rounded,
              size: 46, color: AppColors.primary),
        ),
        const SizedBox(height: 14),
        const Text(
          'Koi alert nahi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1B1B1B),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Nayi disease ya mausam ki khabar yahan nazar aayegi.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
        ),
      ],
    ),
  );
}