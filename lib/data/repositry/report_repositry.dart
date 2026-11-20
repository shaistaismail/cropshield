import 'dart:io';
import '../../core/constant/firestore.dart';

import '../../core/services/firestorage_service.dart';
import '../../core/services/firestore_service.dart';
import '../../core/services/ml_service.dart';

import '../models/disease_report_model.dart';

class ReportRepository {
  final FirestoreService _db = FirestoreService();
  final StorageService _storage = StorageService();
  final MlService _ml = MlService();

  /// Image ko model se guzar kar report banata hai (abhi save nahi hoti).
  Future<DiseaseReportModel> detectDisease(File image) async {
    final r = await _ml.predict(image);

    // PlantVillage labels: "Tomato___Early_blight" ya "Tomato Early Blight"
    final cleaned = r.label.replaceAll('___', ' ').replaceAll('_', ' ').trim();
    final parts = cleaned.split(' ');
    final crop = parts.first;
    final disease =
    parts.length > 1 ? parts.sublist(1).join(' ') : 'Unknown';
    final info = _diseaseInfo(disease);

    return DiseaseReportModel(
      crop: crop,
      disease: disease,
      confidence: r.confidence,
      localPath: image.path,
      symptoms: info['symptoms']!,
      treatments: info['treatments']!,
    );
  }

  /// Image Storage mein, data Firestore mein.
  Future<void> saveReport(DiseaseReportModel report, String uid,
      {String farmId = ''}) async {
    String url = '';
    if (report.localPath.isNotEmpty) {
      url = await _storage.uploadFile(
        file: File(report.localPath),
        folder: FirestorePaths.reportImages,
        fileName: '${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
    }
    final toSave = report.copyWith(userId: uid, farmId: farmId, imageUrl: url);
    await _db.add(FirestorePaths.reports, toSave.toMap());
  }

  Stream<List<DiseaseReportModel>> watchReports(String uid) {
    return _db
        .stream(FirestorePaths.reports, whereField: 'userId', isEqualTo: uid)
        .map((snap) {
      final list = snap.docs
          .map((d) => DiseaseReportModel.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }

  Future<void> deleteReport(DiseaseReportModel r) async {
    if (r.imageUrl.isNotEmpty) {
      try {
        await _storage.deleteByUrl(r.imageUrl);
      } catch (_) {}
    }
    await _db.delete(FirestorePaths.reports, r.id);
  }

  /// Chhota local knowledge base. Apni marzi se barha sakte hain.
  Map<String, List<String>> _diseaseInfo(String disease) {
    final d = disease.toLowerCase();

    if (d.contains('healthy')) {
      return {
        'symptoms': ['No visible disease symptoms'],
        'treatments': [
          'Keep monitoring regularly',
          'Maintain proper watering',
          'Ensure good air circulation',
        ],
      };
    }
    if (d.contains('early blight')) {
      return {
        'symptoms': ['Brown spots with rings', 'Leaf yellowing'],
        'treatments': [
          'Remove infected leaves',
          'Use copper-based fungicide',
          'Ensure good air circulation',
          'Avoid overhead watering',
        ],
      };
    }
    if (d.contains('late blight')) {
      return {
        'symptoms': ['Dark water-soaked patches', 'White mold under leaves'],
        'treatments': [
          'Remove and destroy infected plants',
          'Apply recommended fungicide',
          'Avoid overhead watering',
        ],
      };
    }
    if (d.contains('leaf mold')) {
      return {
        'symptoms': ['Yellow spots on upper leaf', 'Olive mold underneath'],
        'treatments': [
          'Improve ventilation',
          'Reduce humidity',
          'Apply fungicide if severe',
        ],
      };
    }
    if (d.contains('rust')) {
      return {
        'symptoms': ['Orange or brown pustules', 'Leaf drying'],
        'treatments': [
          'Remove infected leaves',
          'Apply sulfur-based fungicide',
          'Avoid wetting leaves',
        ],
      };
    }
    return {
      'symptoms': ['Abnormal spots or discoloration on leaves'],
      'treatments': [
        'Isolate affected plants',
        'Remove infected leaves',
        'Consult an agriculture expert',
      ],
    };
  }
}