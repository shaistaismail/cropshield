import 'package:flutter/material.dart';

class DailyWeather {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final double rain; // mm
  final int rainChance; // %
  final double wind; // km/h
  final int code;

  DailyWeather({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.rain,
    required this.rainChance,
    required this.wind,
    required this.code,
  });
}

class WeatherAdvice {
  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final bool isWarning;

  WeatherAdvice({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
    this.isWarning = true,
  });
}

class WeatherModel {
  final String city;
  final double temp;
  final double? feelsLike; // NEW
  final int humidity;
  final double wind;
  final double rain;
  final int code;
  final DateTime? sunrise; // NEW (aaj ka)
  final DateTime? sunset; // NEW (aaj ka)
  final List<DailyWeather> daily;
  final DateTime fetchedAt;

  WeatherModel({
    required this.city,
    required this.temp,
    this.feelsLike,
    required this.humidity,
    required this.wind,
    required this.rain,
    required this.code,
    this.sunrise,
    this.sunset,
    required this.daily,
    DateTime? fetchedAt,
  }) : fetchedAt = fetchedAt ?? DateTime.now();

  factory WeatherModel.fromJson(String city, Map<String, dynamic> j) {
    final cur = j['current'] as Map<String, dynamic>;
    final d = j['daily'] as Map<String, dynamic>;
    final times = (d['time'] as List).cast<String>();

    double n(dynamic v) => (v as num?)?.toDouble() ?? 0;

    // Safe list read: list na ho ya index na ho to null
    dynamic at(String key, int i) {
      final l = d[key];
      if (l is List && i < l.length) return l[i];
      return null;
    }

    DateTime? dt(dynamic v) => v == null ? null : DateTime.tryParse('$v');

    final daily = <DailyWeather>[
      for (int i = 0; i < times.length; i++)
        DailyWeather(
          date: DateTime.parse(times[i]),
          maxTemp: n(at('temperature_2m_max', i)),
          minTemp: n(at('temperature_2m_min', i)),
          rain: n(at('precipitation_sum', i)),
          rainChance: n(at('precipitation_probability_max', i)).round(),
          wind: n(at('wind_speed_10m_max', i)),
          code: n(at('weather_code', i)).round(),
        ),
    ];

    return WeatherModel(
      city: city,
      temp: n(cur['temperature_2m']),
      feelsLike: (cur['apparent_temperature'] as num?)?.toDouble(),
      humidity: n(cur['relative_humidity_2m']).round(),
      wind: n(cur['wind_speed_10m']),
      rain: n(cur['precipitation']),
      code: n(cur['weather_code']).round(),
      sunrise: dt(at('sunrise', 0)),
      sunset: dt(at('sunset', 0)),
      daily: daily,
    );
  }

  /// Fasal ke liye alerts/salah
  List<WeatherAdvice> get advice {
    final list = <WeatherAdvice>[];
    final maxRain =
    daily.take(2).fold<double>(0, (a, e) => e.rain > a ? e.rain : a);
    final maxTemp = daily
        .take(2)
        .fold<double>(-100, (a, e) => e.maxTemp > a ? e.maxTemp : a);
    final minTemp = daily
        .take(2)
        .fold<double>(100, (a, e) => e.minTemp < a ? e.minTemp : a);
    final maxWind =
    daily.take(2).fold<double>(0, (a, e) => e.wind > a ? e.wind : a);

    if (maxRain >= 10) {
      list.add(WeatherAdvice(
        title: 'Heavy rain expected',
        message:
        'Agle 2 din mein ${maxRain.toStringAsFixed(0)} mm barish. Spray na karein aur paani nikasi check karein.',
        icon: Icons.water_drop,
        color: const Color(0xFF1976D2),
      ));
    }
    if (maxTemp >= 42) {
      list.add(WeatherAdvice(
        title: 'Garmi ki lehar',
        message:
        'Temperature ${maxTemp.toStringAsFixed(0)}°C tak ja sakta hai. Subah ya shaam sinchai dein.',
        icon: Icons.wb_sunny,
        color: const Color(0xFFE65100),
      ));
    }
    if (minTemp <= 2) {
      list.add(WeatherAdvice(
        title: 'Pala (frost) ka khatra',
        message:
        'Raat ka temperature ${minTemp.toStringAsFixed(0)}°C. Nazuk fasal ko dhaanpein.',
        icon: Icons.ac_unit,
        color: const Color(0xFF0097A7),
      ));
    }
    if (maxWind >= 50) {
      list.add(WeatherAdvice(
        title: 'Tez hawa',
        message:
        'Hawa ${maxWind.toStringAsFixed(0)} km/h tak. Tunnels aur lambi fasal ko sahara dein.',
        icon: Icons.air,
        color: const Color(0xFF6D4C41),
      ));
    }
    if (humidity >= 80 && temp >= 18 && temp <= 30) {
      list.add(WeatherAdvice(
        title: 'Bimari ka khatra (Blight / Fungus)',
        message:
        'Nami $humidity% hai. Patton par daag check karein aur zaroorat ho to fungicide ka istemal karein.',
        icon: Icons.coronavirus_outlined,
        color: const Color(0xFFC62828),
      ));
    }

    if (list.isEmpty) {
      list.add(WeatherAdvice(
        title: 'Mausam theek hai',
        message:
        'Abhi koi khaas khatra nahi. Fasal ki rozana nigrani jari rakhein.',
        icon: Icons.check_circle,
        color: const Color(0xFF2E7D32),
        isWarning: false,
      ));
    }
    return list;
  }
}

/// Open-Meteo weather code → text
String weatherText(int code) {
  if (code == 0) return 'clear sky';
  if (code <= 2) return 'cloudy';
  if (code == 3) return 'cludy sky';
  if (code == 45 || code == 48) return 'Dhund / Kohra';
  if (code >= 51 && code <= 57) return 'low rain';
  if (code >= 61 && code <= 67) return 'rain';
  if (code >= 71 && code <= 77) return 'snow';
  if (code >= 80 && code <= 82) return 'heavy rain';
  if (code >= 95) return 'storm';
  return 'season';
}

IconData weatherIcon(int code) {
  if (code == 0) return Icons.wb_sunny;
  if (code <= 2) return Icons.wb_cloudy_outlined;
  if (code == 3) return Icons.cloud;
  if (code == 45 || code == 48) return Icons.foggy;
  if (code >= 51 && code <= 67) return Icons.grain;
  if (code >= 71 && code <= 77) return Icons.ac_unit;
  if (code >= 80 && code <= 82) return Icons.water_drop;
  if (code >= 95) return Icons.thunderstorm;
  return Icons.cloud_queue;
}