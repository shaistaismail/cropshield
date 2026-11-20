import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/image_picker_helper.dart';

import '../../../data/models/user_model.dart';
import '../../core/services/firestorage_service.dart';
import '../../data/repositry/auth_repositry.dart';

class ProfileProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();
  final StorageService _storage = StorageService();

  bool isSaving = false;
  String? error;

  /// Naam, phone, city save. Updated user wapas deta hai (fail par null).
  Future<UserModel?> save(UserModel updated) async {
    isSaving = true;
    error = null;
    notifyListeners();
    try {
      await _repo.updateProfile(updated);
      isSaving = false;
      notifyListeners();
      return updated;
    } catch (e) {
      error = 'Save nahi ho saka: $e';
      isSaving = false;
      notifyListeners();
      return null;
    }
  }

  /// Camera ya gallery se photo le kar upload + save.
  Future<UserModel?> changePhoto(UserModel user, ImageSource source) async {
    final file = await ImagePickerHelper.pick(source);
    if (file == null) return null;

    isSaving = true;
    error = null;
    notifyListeners();
    try {
      final url = await _storage.uploadFile(
        file: file,
        folder: 'profile_images',
        fileName: '${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      // Purani photo hata do (fail ho to ignore)
      if (user.photoUrl.isNotEmpty) {
        try {
          await _storage.deleteByUrl(user.photoUrl);
        } catch (_) {}
      }

      final updated = user.copyWith(photoUrl: url);
      await _repo.updateProfile(updated);
      isSaving = false;
      notifyListeners();
      return updated;
    } catch (e) {
      error = 'Photo upload nahi ho saki: $e';
      isSaving = false;
      notifyListeners();
      return null;
    }
  }
}