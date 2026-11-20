import 'dart:async';
import 'package:flutter/material.dart';

import '../../data/repositry/chat_repositry.dart';
import '../../data/repositry/form_repositry.dart';
import '../../data/repositry/report_repositry.dart';


class HomeProvider extends ChangeNotifier {
  final _farmRepo = FarmRepository();
  final _reportRepo = ReportRepository();
  final _chatRepo = ChatRepository();

  StreamSubscription? _a, _b, _c;
  int farms = 0;
  int reports = 0;
  int experts = 0;
  int healthPercent = 100;

  String get healthLabel =>
      healthPercent >= 80 ? 'Good' : (healthPercent >= 50 ? 'Fair' : 'Poor');

  void init(String uid) {
    _a?.cancel();
    _b?.cancel();
    _c?.cancel();

    _a = _farmRepo.watchFarms(uid).listen((l) {
      farms = l.length;
      notifyListeners();
    });

    _b = _reportRepo.watchReports(uid).listen((l) {
      reports = l.length;
      final recent = l.take(10).toList();
      if (recent.isEmpty) {
        healthPercent = 100;
      } else {
        final healthy = recent.where((r) => r.isHealthy).length;
        healthPercent = (healthy / recent.length * 100).round();
      }
      notifyListeners();
    });

    _c = _chatRepo.watchExperts().listen((l) {
      experts = l.length;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _a?.cancel();
    _b?.cancel();
    _c?.cancel();
    super.dispose();
  }
}