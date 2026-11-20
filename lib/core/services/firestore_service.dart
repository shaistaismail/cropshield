import 'package:cloud_firestore/cloud_firestore.dart';

/// Generic helper: baaki repositories isi ko use karengi.
class FirestoreService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Future<void> set(String path, String id, Map<String, dynamic> data,
      {bool merge = true}) =>
      db.collection(path).doc(id).set(data, SetOptions(merge: merge));

  Future<String> add(String path, Map<String, dynamic> data) async {
    final ref = await db.collection(path).add(data);
    return ref.id;
  }

  Future<void> update(String path, String id, Map<String, dynamic> data) =>
      db.collection(path).doc(id).update(data);

  Future<void> delete(String path, String id) =>
      db.collection(path).doc(id).delete();

  Future<DocumentSnapshot<Map<String, dynamic>>> get(String path, String id) =>
      db.collection(path).doc(id).get();

  Stream<QuerySnapshot<Map<String, dynamic>>> stream(
      String path, {
        String? whereField,
        dynamic isEqualTo,
        String? orderBy,
        bool descending = true,
        int? limit,
      }) {
    Query<Map<String, dynamic>> q = db.collection(path);
    if (whereField != null) q = q.where(whereField, isEqualTo: isEqualTo);
    if (orderBy != null) q = q.orderBy(orderBy, descending: descending);
    if (limit != null) q = q.limit(limit);
    return q.snapshots();
  }
}