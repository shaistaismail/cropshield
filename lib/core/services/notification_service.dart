import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  static StreamSubscription<String>? _tokenSub;
  static StreamSubscription<RemoteMessage>? _msgSub;

  Future<void> init(String uid) async {
    try {
      await _fcm.requestPermission();

      // ignore: deprecated_member_use
      final token = await _fcm.getToken();
      if (token != null) await _saveToken(uid, token);

      // Purani listener band karo, warna har login par naye jama hote hain
      await _tokenSub?.cancel();
      // ignore: deprecated_member_use
      _tokenSub = _fcm.onTokenRefresh.listen((t) => _saveToken(uid, t));

      await _msgSub?.cancel();
      _msgSub = FirebaseMessaging.onMessage.listen((msg) {
        // Foreground notification: yahan SnackBar ya local notification
      });
    } catch (_) {
      // Permission na mile ya web par ho, to app na ruke
    }
  }

  Future<void> _saveToken(String uid, String token) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set({'fcmToken': token}, SetOptions(merge: true));
  }

  Future<void> subscribeToCity(String city) async {
    try {
      await _fcm.subscribeToTopic('city_${city.toLowerCase()}');
    } catch (_) {}
  }

  Future<void> unsubscribeFromCity(String city) async {
    try {
      await _fcm.unsubscribeFromTopic('city_${city.toLowerCase()}');
    } catch (_) {}
  }
}