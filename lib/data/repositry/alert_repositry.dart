import '../../core/constant/firestore.dart';

import '../../core/services/firestore_service.dart';
import '../models/alert_model.dart';

class AlertRepository {
  final FirestoreService _db = FirestoreService();

  /// City ke alerts. City khali ho to sab alerts.
  Stream<List<AlertModel>> watchAlerts({String city = ''}) {
    return _db
        .stream(
      FirestorePaths.alerts,
      whereField: city.isEmpty ? null : 'city',
      isEqualTo: city.isEmpty ? null : city,
    )
        .map((snap) {
      final list =
      snap.docs.map((d) => AlertModel.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }

  Future<void> createAlert(AlertModel alert) =>
      _db.add(FirestorePaths.alerts, alert.toMap());
}