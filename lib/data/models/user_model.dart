import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String role; // farmer / expert
  final String photoUrl;
  final String city;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.name,
    this.phone = '',
    this.email = '',
    this.role = 'farmer',
    this.photoUrl = '',
    this.city = '',
    this.createdAt,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> m) => UserModel(
    uid: id,
    name: m['name'] ?? '',
    phone: m['phone'] ?? '',
    email: m['email'] ?? '',
    role: m['role'] ?? 'farmer',
    photoUrl: m['photoUrl'] ?? '',
    city: m['city'] ?? '',
    createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'phone': phone,
    'email': email,
    'role': role,
    'photoUrl': photoUrl,
    'city': city,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  UserModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? photoUrl,
    String? city,
  }) =>
      UserModel(
        uid: uid,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        role: role,
        photoUrl: photoUrl ?? this.photoUrl,
        city: city ?? this.city,
        createdAt: createdAt,
      );
}