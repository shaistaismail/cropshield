import 'dart:async';
import 'package:flutter/material.dart';

import '../../../data/models/alert_model.dart';
import '../../core/services/weather_service.dart';
import '../../data/models/weather_model.dart';
import '../../data/repositry/alert_repositry.dart';

class AlertProvider extends ChangeNotifier {
  final AlertRepository _repo = AlertRepository();
  final WeatherService _weatherService = WeatherService();
  StreamSubscription? _sub;

  List<AlertModel> _remote = [];
  List<AlertModel> _weatherAlerts = [];
  DateTime? _lastSeen;
  bool isLoading = true;
  String _city = '';

  /// Firestore (GitHub script) ka weather alert aa chuka ho to local wale
  /// nahi dikhate, taake ek hi alert do dafa na nazar aaye.
  List<AlertModel> get alerts {
    final hasRemoteWeather = _remote.any((a) => a.type == 'weather');
    return [
      if (!hasRemoteWeather) ..._weatherAlerts,
      ..._remote,
    ];
  }

  int get unreadCount => alerts
      .where((a) =>
  a.createdAt != null &&
      (_lastSeen == null || a.createdAt!.isAfter(_lastSeen!)))
      .length;

  void init(String city) {
    city = city.trim();
    final cityChanged = city.toLowerCase() != _city.toLowerCase();
    _city = city;

    // Shehar badla to purane weather alerts hata do
    if (cityChanged) _weatherAlerts = [];

    _sub?.cancel();
    isLoading = true;
    notifyListeners();

    _sub = _repo.watchAlerts(city: city).listen((list) {
      _remote = list;
      isLoading = false;
      notifyListeners();
    }, onError: (_) {
      isLoading = false;
      notifyListeners();
    });

    _loadWeather(city);
  }

  /// Open-Meteo se mausam le kar khatre wali salah ko alerts bana deta hai.
  Future<void> _loadWeather(String city) async {
    if (city.isEmpty) return;
    try {
      final WeatherModel w = await _weatherService.fetch(city);

      // Dobara shehar badal chuka ho to purana jawab ignore karo
      if (city.toLowerCase() != _city.toLowerCase()) return;

      _weatherAlerts = w.advice
          .where((a) => a.isWarning)
          .map((a) => AlertModel(
        type: 'weather',
        title: a.title,
        message: a.message, // poori description / salah
        city: w.city,
        createdAt: w.fetchedAt,
      ))
          .toList();
      notifyListeners();
    } catch (_) {
      // Internet na ho ya shehar na mile to chup-chaap ignore
    }
  }

  void markSeen() {
    _lastSeen = DateTime.now();
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}