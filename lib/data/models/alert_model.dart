import 'package:cloud_firestore/cloud_firestore.dart';

class AlertModel {
  final String id;
  final String type; // disease / weather / tip
  final String title;
  final String message;
  final String city;
  final String imageUrl;
  final DateTime? createdAt;

  AlertModel({
    this.id = '',
    required this.type,
    required this.title,
    required this.message,
    this.city = '',
    this.imageUrl = '',
    this.createdAt,
  });

  factory AlertModel.fromMap(String id, Map<String, dynamic> m) => AlertModel(
    id: id,
    type: m['type'] ?? 'tip',
    title: m['title'] ?? '',
    message: m['message'] ?? '',
    city: m['city'] ?? '',
    imageUrl: m['imageUrl'] ?? '',
    createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
  );

  Map<String, dynamic> toMap() => {
    'type': type,
    'title': title,
    'message': message,
    'city': city,
    'imageUrl': imageUrl,
    'createdAt': FieldValue.serverTimestamp(),
  };
}