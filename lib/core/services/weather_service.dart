import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../data/models/weather_model.dart';

class WeatherService {
  static const _timeout = Duration(seconds: 15);

  Future<WeatherModel> fetch(String city) async {
    // 1) City → latitude/longitude
    final geoRes = await http
        .get(Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': city,
      'count': '1',
    }))
        .timeout(_timeout);

    if (geoRes.statusCode != 200) {
      throw Exception('City search fail (${geoRes.statusCode})');
    }
    final geo = jsonDecode(geoRes.body) as Map<String, dynamic>;
    final results = geo['results'] as List?;
    if (results == null || results.isEmpty) {
      throw Exception('"$city" shehar nahi mila. Settings mein sahi naam likhein.');
    }
    final lat = results.first['latitude'];
    final lon = results.first['longitude'];

    // 2) Mausam
    final res = await http
        .get(Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$lat',
      'longitude': '$lon',
      'current':
      'temperature_2m,relative_humidity_2m,wind_speed_10m,precipitation,weather_code',
      'daily':
      'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,wind_speed_10m_max',
      'forecast_days': '5',
      'timezone': 'auto',
    }))
        .timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('Mausam load nahi hua (${res.statusCode})');
    }
    return WeatherModel.fromJson(
      city,
      jsonDecode(res.body) as Map<String, dynamic>,
    );
  }
}