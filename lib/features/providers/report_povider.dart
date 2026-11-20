import 'dart:async';
import 'package:flutter/material.dart';
import '../../../data/models/disease_report_model.dart';
import '../../data/repositry/report_repositry.dart';


class ReportProvider extends ChangeNotifier {
  final ReportRepository _repo = ReportRepository();
  StreamSubscription? _sub;

  List<DiseaseReportModel> reports = [];
  bool isLoading = true;
  String? error;

  void init(String uid) {
    _sub?.cancel();
    isLoading = true;
    _sub = _repo.watchReports(uid).listen((l) {
      reports = l;
      isLoading = false;
      notifyListeners();
    }, onError: (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
    });
  }

  Future<bool> delete(DiseaseReportModel r) async {
    try {
      await _repo.deleteReport(r);
      return true;
    } catch (e) {
      error = 'Delete nahi ho saka: $e';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}