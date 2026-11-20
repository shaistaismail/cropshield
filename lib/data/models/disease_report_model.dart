import 'package:cloud_firestore/cloud_firestore.dart';

class DiseaseReportModel {
  final String id;
  final String userId;
  final String farmId;
  final String crop;
  final String disease;
  final double confidence;
  final String imageUrl;
  final String localPath; // Save se pehle ki local image
  final List<String> symptoms;
  final List<String> treatments;
  final DateTime? createdAt;

  DiseaseReportModel({
    this.id = '',
    this.userId = '',
    this.farmId = '',
    required this.crop,
    required this.disease,
    required this.confidence,
    this.imageUrl = '',
    this.localPath = '',
    this.symptoms = const [],
    this.treatments = const [],
    this.createdAt,
  });

  bool get isHealthy => disease.toLowerCase().contains('healthy');

  factory DiseaseReportModel.fromMap(String id, Map<String, dynamic> m) =>
      DiseaseReportModel(
        id: id,
        userId: m['userId'] ?? '',
        farmId: m['farmId'] ?? '',
        crop: m['crop'] ?? '',
        disease: m['disease'] ?? '',
        confidence: (m['confidence'] ?? 0).toDouble(),
        imageUrl: m['imageUrl'] ?? '',
        symptoms: List<String>.from(m['symptoms'] ?? []),
        treatments: List<String>.from(m['treatments'] ?? []),
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      );

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'farmId': farmId,
    'crop': crop,
    'disease': disease,
    'confidence': confidence,
    'imageUrl': imageUrl,
    'symptoms': symptoms,
    'treatments': treatments,
    'createdAt': FieldValue.serverTimestamp(),
  };

  DiseaseReportModel copyWith({
    String? userId,
    String? farmId,
    String? imageUrl,
    String? localPath,
  }) =>
      DiseaseReportModel(
        id: id,
        userId: userId ?? this.userId,
        farmId: farmId ?? this.farmId,
        crop: crop,
        disease: disease,
        confidence: confidence,
        imageUrl: imageUrl ?? this.imageUrl,
        localPath: localPath ?? this.localPath,
        symptoms: symptoms,
        treatments: treatments,
        createdAt: createdAt,
      );
}