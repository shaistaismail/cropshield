import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../data/models/disease_report_model.dart';
import '../../data/repositry/report_repositry.dart';


class AnalyticsProvider extends ChangeNotifier {
  final ReportRepository _repo = ReportRepository();
  StreamSubscription? _sub;

  List<DiseaseReportModel> reports = [];
  List<double> monthlyHealth = [];
  List<String> monthLabels = [];
  int healthPercent = 100;
  bool isLoading = true;

  String get healthLabel =>
      healthPercent >= 80 ? 'Good' : (healthPercent >= 50 ? 'Fair' : 'Poor');

  void init(String uid) {
    _sub?.cancel();
    isLoading = true;
    _sub = _repo.watchReports(uid).listen((list) {
      reports = list;
      _calculate();
      isLoading = false;
      notifyListeners();
    });
  }

  void _calculate() {
    // Overall: pichli 10 reports
    final recent = reports.take(10).toList();
    healthPercent = recent.isEmpty
        ? 100
        : (recent.where((r) => r.isHealthy).length / recent.length * 100)
        .round();

    // Pichle 4 mahine ka graph
    final now = DateTime.now();
    monthlyHealth = [];
    monthLabels = [];
    double previous = 100;
    for (int i = 3; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final inMonth = reports.where((r) =>
      r.createdAt != null &&
          r.createdAt!.year == m.year &&
          r.createdAt!.month == m.month);
      final value = inMonth.isEmpty
          ? previous
          : inMonth.where((r) => r.isHealthy).length / inMonth.length * 100;
      previous = value;
      monthlyHealth.add(value);
      monthLabels.add(DateFormat('MMM').format(m));
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}