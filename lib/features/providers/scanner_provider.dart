import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/utils/image_picker_helper.dart';
import '../../../data/models/disease_report_model.dart';
import '../../data/repositry/report_repositry.dart';


class ScannerProvider extends ChangeNotifier {
  final ReportRepository _repo = ReportRepository();

  File? image;
  DiseaseReportModel? result;
  bool isLoading = false;
  bool isSaving = false;
  bool saved = false;
  String? error;

  Future<void> pickImage(ImageSource source) async {
    final f = await ImagePickerHelper.pick(source);
    if (f == null) return;
    image = f;
    result = null;
    saved = false;
    error = null;
    notifyListeners();
  }

  Future<bool> analyze() async {
    if (image == null) return false;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      result = await _repo.detectDisease(image!);
      saved = false;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Analyze nahi ho saka: $e';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> saveReport(String uid, {String farmId = ''}) async {
    if (result == null || saved) return false;
    isSaving = true;
    error = null;
    notifyListeners();
    try {
      await _repo.saveReport(result!, uid, farmId: farmId);
      saved = true;
      isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Save nahi ho saka: $e';
      isSaving = false;
      notifyListeners();
      return false;
    }
  }

  void reset() {
    image = null;
    result = null;
    saved = false;
    error = null;
    notifyListeners();
  }
}