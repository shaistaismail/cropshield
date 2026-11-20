import 'package:cloud_firestore/cloud_firestore.dart';

class FarmModel {
  final String id;
  final String ownerId;
  final String name;
  final String crop;
  final double acres;
  final String city;
  final String status; // Active / Inactive
  final String imageUrl;
  final DateTime? createdAt;

  FarmModel({
    this.id = '',
    required this.ownerId,
    required this.name,
    required this.crop,
    required this.acres,
    required this.city,
    this.status = 'Active',
    this.imageUrl = '',
    this.createdAt,
  });

  /// Repository mein yehi use karein: FarmModel.fromDoc(doc)
  /// Isme argument order ka masla ho hi nahi sakta.
  factory FarmModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) =>
      FarmModel.fromMap(d.id, d.data() ?? {});

  /// Order: PEHLE id, PHIR map  ->  FarmModel.fromMap(doc.id, doc.data())
  factory FarmModel.fromMap(String id, Map<String, dynamic> m) {
    final created = m['createdAt'];
    return FarmModel(
      id: id,
      ownerId: (m['ownerId'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      crop: (m['crop'] ?? '').toString(),
      acres: double.tryParse('${m['acres']}') ?? 0.0,
      city: (m['city'] ?? '').toString(),
      status: (m['status'] ?? 'Active').toString(),
      imageUrl: (m['imageUrl'] ?? '').toString(),
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'ownerId': ownerId,
    'name': name,
    'crop': crop,
    'acres': acres,
    'city': city,
    'status': status,
    'imageUrl': imageUrl,
    'createdAt': FieldValue.serverTimestamp(),
  };
}