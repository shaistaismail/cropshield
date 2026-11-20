import 'dart:async';
import 'package:flutter/material.dart';

import '../../data/models/form_model.dart';
import '../../data/repositry/form_repositry.dart';

class FarmProvider extends ChangeNotifier {
  final FarmRepository _repo = FarmRepository();
  StreamSubscription? _sub;

  List<FarmModel> farms = [];
  bool isLoading = true;
  bool isSaving = false;
  String? error;

  void init(String uid) {
    _sub?.cancel();
    isLoading = true;
    _sub = _repo.watchFarms(uid).listen((list) {
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      farms = list;
      isLoading = false;
      notifyListeners();
    }, onError: (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
    });
  }

  Future<bool> addFarm(FarmModel farm) async {
    isSaving = true;
    error = null;
    notifyListeners();
    try {
      await _repo.addFarm(farm);
      isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Farm save nahi ho saka: $e';
      isSaving = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleStatus(FarmModel f) => _repo.updateFarm(
      f.id, {'status': f.status == 'Active' ? 'Inactive' : 'Active'});

  Future<void> deleteFarm(String id) => _repo.deleteFarm(id);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}