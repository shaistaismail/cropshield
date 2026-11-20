import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/weather_model.dart';
import '../providers/auth_provider.dart';
import '../providers/weather_provider.dart';

// ---------------------------------------------------------------------
//  Mausam ki qism
// ---------------------------------------------------------------------
enum _Sky { clear, partly, cloudy, fog, rain, snow, storm }

_Sky _skyOf(int c) {
  if (c == 0) return _Sky.clear;
  if (c <= 2) return _Sky.partly;
  if (c == 3) return _Sky.cloudy;
  if (c == 45 || c == 48) return _Sky.fog;
  if (c >= 95) return _Sky.storm;
  if ((c >= 71 && c <= 77) || c == 85 || c == 86) return _Sky.snow;
  if ((c >= 51 && c <= 67) || (c >= 80 && c <= 82)) return _Sky.rain;
  return _Sky.cloudy;
}

List<Color> _gradientOf(_Sky s) {
  switch (s) {
    case _Sky.clear:
      return const [Color(0xFF1565C0), Color(0xFF42A5F5), Color(0xFF90CAF9)];
    case _Sky.partly:
      return const [Color(0xFF1E6FC8), Color(0xFF5BA4E6), Color(0xFFA5CDEF)];
    case _Sky.cloudy:
      return const [Color(0xFF455A64), Color(0xFF6B8794), Color(0xFF90A4AE)];
    case _Sky.fog:
      return const [Color(0xFF546E7A), Color(0xFF78909C), Color(0xFFA7B6BE)];
    case _Sky.rain:
      return const [Color(0xFF263238), Color(0xFF37505C), Color(0xFF546E7A)];
    case _Sky.snow:
      return const [Color(0xFF4F6B7A), Color(0xFF7894A3), Color(0xFFA9BEC9)];
    case _Sky.storm:
      return const [Color(0xFF12121F), Color(0xFF26263F), Color(0xFF3F3F5E)];
  }
}

/// Temperature ke hisaab se colour
Color _tempColor(double t) {
  if (t < 10) return const Color(0xFF64B5F6);
  if (t < 20) return const Color(0xFF4DD0E1);
  if (t < 28) return const Color(0xFFFFEE58);
  if (t < 36) return const Color(0xFFFFA726);
  return const Color(0xFFEF5350);
}

String _fmtDur(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours;
  final m = d.inMinutes % 60;
  return h > 0 ? '${h}h ${m}m' : '${m}m';
}

const List<String> _kCities = [
  'karor',
  'Lahore', 'Karachi', 'Islamabad', 'Rawalpindi', 'Faisalabad', 'Multan',
  'Gujranwala', 'Gujrat','layyah' ,'Sialkot', 'Peshawar', 'Quetta', 'Hyderabad',
  'Bahawalpur', 'Sargodha', 'Sahiwal', 'Sukkur', 'Larkana', 'Mardan',
  'Abbottabad', 'Jhelum', 'Okara', 'Rahim Yar Khan', 'Dera Ghazi Khan',
  'Mirpur', 'Muzaffarabad',
];

// ---------------------------------------------------------------------
//  Screen
// ---------------------------------------------------------------------
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  Timer? _clock;

  String _city = 'Karor';
  int _day = 0; // selected day index

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(seconds: 24))
      ..repeat();

    // Sunset countdown har 30 second mein update
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userCity = context.read<AuthProvider>().user?.city ?? '';
      if (userCity.trim().isNotEmpty) _city = userCity.trim();
      _load();
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _load({bool force = false}) =>
      context.read<WeatherProvider>().load(_city, force: force);

  Future<void> _refresh() => _load(force: true);

  Future<void> _pickCity() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CitySheet(current: _city),
    );
    if (picked == null || picked.trim().isEmpty) return;
    setState(() {
      _city = picked.trim();
      _day = 0;
    });
    _load(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WeatherProvider>();
    final w = p.weather;

    int? code;
    if (w != null) {
      if (_day == 0 || w.daily.isEmpty) {
        code = w.code;
      } else {
        code = w.daily[_day.clamp(0, w.daily.length - 1)].code;
      }
    }
    final sky = code == null ? _Sky.partly : _skyOf(code);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text('Weather Alert',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
              icon: const Icon(Icons.location_city), onPressed: _pickCity),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 700),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _gradientOf(sky),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: _SkyPainter(sky, _anim)),
            ),
          ),
          SafeArea(child: _body(p, w)),
        ],
      ),
    );
  }

  Widget _body(WeatherProvider p, WeatherModel? w) {
    if (p.isLoading && w == null) {
      return const Center(
          child: CircularProgressIndicator(color: Colors.white));
    }
    if (w == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _glass(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 52, color: Colors.white),
                const SizedBox(height: 12),
                Text(p.error ?? 'weather no available',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      onPressed: _refresh,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                      ),
                      child: const Text('Try Again'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: _pickCity,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                      child: const Text('select city'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final idx = w.daily.isEmpty ? 0 : _day.clamp(0, w.daily.length - 1);

    return RefreshIndicator(
      onRefresh: _refresh,
      color: Colors.black87,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (w.daily.isNotEmpty) ...[
            _dayTabs(w),
            const SizedBox(height: 14),
          ],
          _hero(w, idx),
          const SizedBox(height: 16),
          if (idx == 0 && w.sunrise != null && w.sunset != null) ...[
            _sunCard(w.sunrise!, w.sunset!),
            const SizedBox(height: 20),
          ],
          if (w.daily.isNotEmpty) ...[
            _sectionTitle('${w.daily.length} day forecast',
                Icons.calendar_month),
            const SizedBox(height: 10),
            _dailyList(w),
            const SizedBox(height: 20),
          ],
          _sectionTitle('crop year', Icons.eco),
          const SizedBox(height: 10),
          ...w.advice.map(_adviceCard),
        ],
      ),
    );
  }

  // ---------------- Widgets ----------------

  Widget _glass(
      {required Widget child, EdgeInsets? padding, double radius = 22}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle(String t, IconData i) => Row(
    children: [
      Icon(i, color: Colors.white, size: 20),
      const SizedBox(width: 8),
      Text(t,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold)),
    ],
  );

  // ----- Upar ke day tabs -----
  Widget _dayTabs(WeatherModel w) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: w.daily.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final d = w.daily[i];
          final sel = i == _day;
          return GestureDetector(
            onTap: () => setState(() => _day = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 62,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: sel
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: sel ? 1 : 0.28),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(i == 0 ? 'Today' : DateFormat('EEE').format(d.date),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: sel ? Colors.black87 : Colors.white)),
                  Icon(weatherIcon(d.code),
                      size: 26, color: sel ? Colors.black87 : Colors.white),
                  Text('${d.maxTemp.toStringAsFixed(0)}°',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: sel ? Colors.black87 : Colors.white)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ----- Bara hero card -----
  Widget _hero(WeatherModel w, int idx) {
    final today = idx == 0 || w.daily.isEmpty;
    final d = w.daily.isEmpty ? null : w.daily[idx];

    final temp = today ? w.temp : d!.maxTemp;
    final code = today ? w.code : d!.code;
    final date = today ? DateTime.now() : d!.date;

    return _glass(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      radius: 28,
      child: Column(
        children: [
          Row(
            children: [
              // City par tap karke badlein
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickCity,
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 4),
                      Text(w.city.isEmpty ? _city : w.city,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700)),
                      const Icon(Icons.keyboard_arrow_down,
                          color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Text(DateFormat('EEE, d MMM').format(date),
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(weatherIcon(code), color: Colors.white, size: 74),
              const SizedBox(width: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(temp.toStringAsFixed(0),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 82,
                          fontWeight: FontWeight.w200,
                          height: 1)),
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('°C',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(weatherText(code),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (today && w.feelsLike != null) ...[
                Text('Feels like ${w.feelsLike!.toStringAsFixed(0)}°',
                    style:
                    const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(width: 14),
              ],
              if (d != null) ...[
                const Icon(Icons.arrow_upward,
                    color: Color(0xFFFFAB91), size: 15),
                Text('${d.maxTemp.toStringAsFixed(0)}°',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_downward,
                    color: Color(0xFF90CAF9), size: 15),
                Text('${d.minTemp.toStringAsFixed(0)}°',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: today
                ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat(Icons.water_drop_outlined, '${w.humidity}%',
                    'Nami (Humidity)'),
                _stat(Icons.air, '${w.wind.toStringAsFixed(0)} km/h',
                    'Air'),
                _stat(Icons.umbrella_outlined,
                    '${w.rain.toStringAsFixed(1)} mm', 'Rain'),
              ],
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat(Icons.umbrella_outlined, '${d!.rainChance}%',
                    'Rain Chances'),
                _stat(Icons.thermostat,
                    '${d.maxTemp.toStringAsFixed(0)}°', 'Maximum '),
                _stat(Icons.ac_unit,
                    '${d.minTemp.toStringAsFixed(0)}°', 'Minimum'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData i, String v, String l) => Column(
    children: [
      Icon(i, color: Colors.white70, size: 20),
      const SizedBox(height: 4),
      Text(v,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold)),
      Text(l, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ],
  );

  // ----- Sunrise / Sunset card -----
  Widget _sunCard(DateTime sunrise, DateTime sunset) {
    final now = DateTime.now();
    final fmt = DateFormat('h:mm a');

    double progress;
    String label;
    String remaining;

    if (now.isBefore(sunrise)) {
      progress = 0;
      label = 'Sunrise ';
      remaining = _fmtDur(sunrise.difference(now));
    } else if (now.isBefore(sunset)) {
      progress = now.difference(sunrise).inSeconds /
          sunset.difference(sunrise).inSeconds;
      label = 'Sunset ';
      remaining = _fmtDur(sunset.difference(now));
    } else {
      progress = 1;
      label = 'Sunrise ';
      remaining =
          _fmtDur(sunrise.add(const Duration(days: 1)).difference(now));
    }

    return _glass(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      radius: 24,
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.wb_twilight, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Text('Sun',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const Spacer(),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('$label $remaining remaining',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            width: double.infinity,
            child: CustomPaint(painter: _SunArcPainter(progress)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sunTime(Icons.wb_sunny_outlined, 'Sunrise', fmt.format(sunrise)),
              _sunTime(Icons.nights_stay_outlined, 'Sunset', fmt.format(sunset)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sunTime(IconData i, String l, String t) => Row(
    children: [
      Icon(i, color: Colors.white70, size: 18),
      const SizedBox(width: 6),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          Text(t,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    ],
  );

  // ----- Din ba din list (temperature range bar ke saath) -----
  Widget _dailyList(WeatherModel w) {
    final lo = w.daily.map((e) => e.minTemp).reduce(math.min);
    final hi = w.daily.map((e) => e.maxTemp).reduce(math.max);
    final span = (hi - lo) == 0 ? 1.0 : (hi - lo);

    return _glass(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      radius: 24,
      child: Column(
        children: List.generate(w.daily.length, (i) {
          final d = w.daily[i];
          final sel = i == _day;
          final start = (d.minTemp - lo) / span;
          final end = (d.maxTemp - lo) / span;

          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _day = i),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(
                color: sel ? Colors.white.withValues(alpha: 0.14) : null,
                borderRadius: BorderRadius.circular(14),
                border: i == w.daily.length - 1
                    ? null
                    : null,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    child: Text(
                        i == 0 ? 'Today' : DateFormat('EEE').format(d.date),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ),
                  Icon(weatherIcon(d.code), color: Colors.white, size: 24),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 40,
                    child: Row(
                      children: [
                        const Icon(Icons.water_drop,
                            color: Colors.white70, size: 12),
                        const SizedBox(width: 2),
                        Text('${d.rainChance}%',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 11.5)),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: Text('${d.minTemp.toStringAsFixed(0)}°',
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: Colors.white70)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LayoutBuilder(builder: (context, c) {
                      final full = c.maxWidth;
                      final left = full * start;
                      final width = math.max(10.0, full * (end - start));
                      return Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              left: left.clamp(0.0, full - width),
                              width: width,
                              top: 0,
                              bottom: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  gradient: LinearGradient(colors: [
                                    _tempColor(d.minTemp),
                                    _tempColor(d.maxTemp),
                                  ]),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 32,
                    child: Text('${d.maxTemp.toStringAsFixed(0)}°',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _adviceCard(WeatherAdvice a) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _glass(
        padding: const EdgeInsets.all(14),
        radius: 20,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: a.color,
              child: Icon(a.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                  const SizedBox(height: 3),
                  Text(a.message,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 13.5, height: 1.35)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
//  City select karne wali bottom sheet
// ---------------------------------------------------------------------
class _CitySheet extends StatefulWidget {
  final String current;
  const _CitySheet({required this.current});

  @override
  State<_CitySheet> createState() => _CitySheetState();
}

class _CitySheetState extends State<_CitySheet> {
  final _ctrl = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = _kCities
        .where((c) => c.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    final canUseTyped = _q.trim().isNotEmpty &&
        !_kCities.any((c) => c.toLowerCase() == _q.trim().toLowerCase());

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Material(
        color: const Color(0xFF1B2A33),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        clipBehavior: Clip.antiAlias, // Yeh corners aur items ko properly clip karega
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Select your city',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _ctrl,
                  style: const TextStyle(color: Colors.white),
                  cursorColor: Colors.white,
                  onChanged: (v) => setState(() => _q = v),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (v) {
                    if (v.trim().isNotEmpty) Navigator.pop(context, v.trim());
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter your city name...',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    if (canUseTyped)
                      ListTile(
                        leading: const Icon(Icons.search, color: Colors.white),
                        title: Text(
                          '"${_q.trim()}" see weather',
                          style: const TextStyle(color: Colors.white),
                        ),
                        onTap: () => Navigator.pop(context, _q.trim()),
                      ),
                    ...list.map((c) {
                      final sel = c.toLowerCase() == widget.current.toLowerCase();
                      return ListTile(
                        leading: Icon(
                          sel ? Icons.check_circle : Icons.location_city,
                          color: sel ? const Color(0xFF81C784) : Colors.white70,
                        ),
                        title: Text(
                          c,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        onTap: () => Navigator.pop(context, c),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
//  Sooraj ka arc painter
// ---------------------------------------------------------------------
class _SunArcPainter extends CustomPainter {
  final double progress; // 0..1
  _SunArcPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final baseY = size.height - 8;
    final r = math.min(size.width / 2 - 12, size.height - 20);
    final rect = Rect.fromCircle(center: Offset(cx, baseY), radius: r);

    // Horizon
    canvas.drawLine(
      Offset(0, baseY),
      Offset(size.width, baseY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 1.2,
    );

    // Poora arc (dhundla)
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    final p = progress.clamp(0.0, 1.0);

    // Guzra hua hissa (roshan)
    if (p > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * p,
        false,
        Paint()
          ..color = const Color(0xFFFFEE58)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Sooraj
    final a = math.pi + math.pi * p;
    final pos = Offset(cx + math.cos(a) * r, baseY + math.sin(a) * r);
    canvas.drawCircle(
      pos,
      16,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFFFF59D).withValues(alpha: 0.9),
          const Color(0x00FFEE58),
        ]).createShader(Rect.fromCircle(center: pos, radius: 16)),
    );
    canvas.drawCircle(pos, 8, Paint()..color = const Color(0xFFFFEE58));
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter old) => old.progress != progress;
}

// ---------------------------------------------------------------------
//  Animated asmaan painter
// ---------------------------------------------------------------------
class _SkyPainter extends CustomPainter {
  final _Sky sky;
  final Animation<double> anim;

  _SkyPainter(this.sky, this.anim) : super(repaint: anim);

  double _r(int i, int s) {
    final x = math.sin(i * 12.9898 + s * 78.233) * 43758.5453;
    return x - x.floor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final w = size.width;
    final h = size.height;

    switch (sky) {
      case _Sky.clear:
        _sun(canvas, w, h, t);
        _clouds(canvas, w, h, t, 1, Colors.white, 0.35);
        _dots(canvas, w, h, t, 45);
        break;
      case _Sky.partly:
        _sun(canvas, w, h, t);
        _clouds(canvas, w, h, t, 4, Colors.white, 0.7);
        _dots(canvas, w, h, t, 45);
        break;
      case _Sky.cloudy:
        _clouds(canvas, w, h, t, 6, const Color(0xFFECEFF1), 0.65);
        _dots(canvas, w, h, t, 40);
        break;
      case _Sky.fog:
        _clouds(canvas, w, h, t, 3, const Color(0xFFECEFF1), 0.5);
        _fog(canvas, w, h, t);
        _dots(canvas, w, h, t, 35);
        break;
      case _Sky.rain:
        _clouds(canvas, w, h, t, 6, const Color(0xFF78909C), 0.85);
        _rain(canvas, w, h, t, 70);
        _dots(canvas, w, h, t, 25);
        break;
      case _Sky.snow:
        _clouds(canvas, w, h, t, 4, const Color(0xFFCFD8DC), 0.7);
        _snow(canvas, w, h, t);
        break;
      case _Sky.storm:
        _clouds(canvas, w, h, t, 7, const Color(0xFF3A3A55), 0.95);
        _rain(canvas, w, h, t, 100);
        _lightning(canvas, w, h, t);
        break;
    }
  }

  /// Upar se neeche girte hue white dots (seamless loop)
  void _dots(Canvas c, double w, double h, double t, int n) {
    for (int i = 0; i < n; i++) {
      final speed = 2 + (i % 3); // poore number: loop seamless
      final y = ((_r(i, 11) + t * speed) % 1.0) * (h + 20) - 10;
      final sway = math.sin(t * 2 * math.pi * (1 + i % 2) + i) * 12;
      final x = _r(i, 12) * w + sway;
      final radius = 1.0 + _r(i, 13) * 2.4;
      final alpha = 0.25 + _r(i, 14) * 0.55;
      c.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  void _sun(Canvas c, double w, double h, double t) {
    final center = Offset(w * 0.78, h * 0.15);
    final pulse = 1 + 0.06 * math.sin(t * 2 * math.pi * 4);

    final glow = Paint()
      ..shader = RadialGradient(colors: [
        const Color(0xFFFFF59D).withValues(alpha: 0.85),
        const Color(0x00FFEE58),
      ]).createShader(Rect.fromCircle(center: center, radius: 130 * pulse));
    c.drawCircle(center, 130 * pulse, glow);

    final ray = Paint()
      ..color = const Color(0xFFFFF176).withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final a = t * 2 * math.pi + i * math.pi / 6;
      c.drawLine(
        center + Offset(math.cos(a), math.sin(a)) * 50,
        center + Offset(math.cos(a), math.sin(a)) * 66,
        ray,
      );
    }
    c.drawCircle(center, 36, Paint()..color = const Color(0xFFFFEE58));
  }

  void _clouds(Canvas c, double w, double h, double t, int count, Color color,
      double alpha) {
    final paint = Paint()..color = color.withValues(alpha: alpha);
    for (int i = 0; i < count; i++) {
      final scale = 0.8 + _r(i, 1) * 1.1;
      final y = h * (0.07 + _r(i, 2) * 0.32);
      final x = ((_r(i, 3) + t) % 1.0) * (w + 400) - 200;
      final p = Path();
      final o = Offset(x, y);
      p.addOval(Rect.fromCircle(
          center: o + Offset(-34 * scale, 4 * scale), radius: 24 * scale));
      p.addOval(Rect.fromCircle(
          center: o + Offset(0, -10 * scale), radius: 32 * scale));
      p.addOval(Rect.fromCircle(
          center: o + Offset(36 * scale, 2 * scale), radius: 26 * scale));
      p.addRRect(RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: o + Offset(0, 14 * scale),
            width: 130 * scale,
            height: 28 * scale),
        Radius.circular(16 * scale),
      ));
      c.drawPath(p, paint);
    }
  }

  void _rain(Canvas c, double w, double h, double t, int n) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < n; i++) {
      final x = _r(i, 4) * w;
      final speed = 14 + (i % 6);
      final y = ((_r(i, 5) + t * speed) % 1.0) * (h + 40) - 20;
      final len = 12 + _r(i, 6) * 12;
      c.drawLine(Offset(x, y), Offset(x - 3, y + len), paint);
    }
  }

  void _snow(Canvas c, double w, double h, double t) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (int i = 0; i < 60; i++) {
      final speed = 4 + (i % 3);
      final y = ((_r(i, 7) + t * speed) % 1.0) * (h + 20) - 10;
      final sway = math.sin(t * 2 * math.pi * (3 + i % 3) + i) * 14;
      final x = _r(i, 8) * w + sway;
      c.drawCircle(Offset(x, y), 1.6 + _r(i, 9) * 2.2, paint);
    }
  }

  void _fog(Canvas c, double w, double h, double t) {
    for (int i = 0; i < 4; i++) {
      final dx = math.sin(t * 2 * math.pi * (1 + i % 2) + i) * 40;
      final y = h * (0.25 + i * 0.16);
      final rect = Rect.fromLTWH(-60 + dx, y, w + 120, 70);
      c.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.22),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }
  }

  void _lightning(Canvas c, double w, double h, double t) {
    final f = (t * 8) % 1.0;
    final flash = f < 0.02 || (f > 0.06 && f < 0.075);
    if (flash) {
      c.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = Colors.white.withValues(alpha: 0.28),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) => old.sky != sky;
}