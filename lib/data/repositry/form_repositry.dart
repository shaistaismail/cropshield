import 'dart:io';

import '../../core/constant/firestore.dart';
import '../../core/services/firestorage_service.dart';
import '../../core/services/firestore_service.dart';
import '../models/form_model.dart';


class FarmRepository {
  final FirestoreService _db = FirestoreService();
  final StorageService _storage = StorageService();

  /// User ke saare farms (live stream).
  /// Sirf `where` hai, is liye composite index ki zaroorat nahi.
  /// Sorting Provider mein hoti hai.
  Stream<List<FarmModel>> watchFarms(String uid) {
    return _db
        .stream(FirestorePaths.farms, whereField: 'ownerId', isEqualTo: uid)
        .map((snap) => snap.docs
        .map((d) => FarmModel.fromMap(d.id, d.data()))
        .toList());
  }

  /// Ek farm ek baar parhna.
  Future<FarmModel?> getFarm(String id) async {
    final doc = await _db.get(FirestorePaths.farms, id);
    if (!doc.exists) return null;
    return FarmModel.fromMap(doc.id, doc.data()!);
  }

  /// Naya farm. Optional `image` ho to pehle Storage mein upload hoti hai.
  /// Naye farm ki id wapas deta hai.
  Future<String> addFarm(FarmModel farm, {File? image}) async {
    var toSave = farm;
    if (image != null) {
      final url = await _storage.uploadFile(
        file: image,
        folder: FirestorePaths.farmImages,
        fileName:
        '${farm.ownerId}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      toSave = FarmModel(
        ownerId: farm.ownerId,
        name: farm.name,
        crop: farm.crop,
        acres: farm.acres,
        city: farm.city,
        status: farm.status,
        imageUrl: url,
      );
    }
    return _db.add(FirestorePaths.farms, toSave.toMap());
  }

  /// Sirf chunindah fields badalna (jaise name, acres, crop).
  Future<void> updateFarm(String id, Map<String, dynamic> data) =>
      _db.update(FirestorePaths.farms, id, data);

  /// Active <-> Inactive.
  Future<void> toggleStatus(FarmModel farm) => updateFarm(farm.id, {
    'status': farm.status == 'Active' ? 'Inactive' : 'Active',
  });

  /// Farm delete. Image ho to Storage se bhi hat jati hai.
  Future<void> deleteFarm(String id) async {
    final farm = await getFarm(id);
    if (farm != null && farm.imageUrl.isNotEmpty) {
      try {
        await _storage.deleteByUrl(farm.imageUrl);
      } catch (_) {
        // image pehle se na ho to ignore
      }
    }
    await _db.delete(FirestorePaths.farms, id);
  }

  /// Kitne farms hain (Home ke Quick Stats ke liye).
  Future<int> countFarms(String uid) async {
    final snap = await _db.db
        .collection(FirestorePaths.farms)
        .where('ownerId', isEqualTo: uid)
        .count()
        .get();
    return snap.count ?? 0;
  }
}