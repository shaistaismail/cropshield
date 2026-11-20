import 'package:flutter/material.dart';

import '../../core/services/weather_service.dart';
import '../../data/models/weather_model.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service = WeatherService();

  WeatherModel? weather;
  bool isLoading = false;
  String? error;

  /// 10 minute tak same city ka data dobara fetch nahi hota
  Future<void> load(String city, {bool force = false}) async {
    city = city.trim();
    if (city.isEmpty) {
      error = 'Pehle Settings mein apna shehar set karein.';
      weather = null;
      notifyListeners();
      return;
    }

    final w = weather;
    final fresh = w != null &&
        w.city.toLowerCase() == city.toLowerCase() &&
        DateTime.now().difference(w.fetchedAt).inMinutes < 10;
    if (fresh && !force) return;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      weather = await _service.fetch(city);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }
    isLoading = false;
    notifyListeners();
  }
}