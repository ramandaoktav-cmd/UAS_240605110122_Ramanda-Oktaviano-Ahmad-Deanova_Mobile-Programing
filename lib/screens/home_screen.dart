import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import '../services/device_location_service.dart';
import '../services/weather_service.dart';
import 'forecast_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final WeatherService? service;
  final DeviceLocationService? locationService;

  const HomeScreen({super.key, this.service, this.locationService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _cityController = TextEditingController();
  late final WeatherService _service;
  late final DeviceLocationService _locationService;
  Future<WeatherReport>? _weatherFuture;
  Future<WeatherReport> Function()? _lastRequest;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? WeatherService();
    _locationService = widget.locationService ?? DeviceLocationService();
  }

  void _search() {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      _showMessage('Masukkan nama kota terlebih dahulu.');
      return;
    }
    _lastRequest = () => _service.fetchWeatherByCity(city);
    setState(() {
      _weatherFuture = _lastRequest!();
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      _lastRequest = () => _service.fetchWeatherAtCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      setState(() {
        _weatherFuture = _lastRequest!();
      });
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _openDetails(WeatherReport report) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForecastDetailScreen(report: report),
      ),
    );
  }

  void _retryWeather() {
    final request = _lastRequest;
    if (request != null) {
      setState(() {
        _weatherFuture = request();
      });
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text('WeatherNow'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
        children: [
          Text('Cuaca di sekitarmu', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(
            'Cari kota atau gunakan lokasi perangkat untuk melihat cuaca terkini.',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
          ),
          const SizedBox(height: 18),
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: _cityController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Bandung',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _search,
                      icon: const Icon(Icons.search),
                      label: const Text('Cari cuaca'),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isLocating ? null : _useCurrentLocation,
                      icon: _isLocating
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: Text(
                        _isLocating
                            ? 'Mengambil lokasi...'
                            : 'Gunakan lokasi saya',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (_weatherFuture == null)
            const _WelcomeCard()
          else
            FutureBuilder<WeatherReport>(
              future: _weatherFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _LoadingCard();
                }
                if (snapshot.hasError) {
                  final message = snapshot.error.toString().replaceFirst(
                    'Exception: ',
                    '',
                  );
                  return _ErrorCard(message: message, onRetry: _retryWeather);
                }
                final report = snapshot.data;
                if (report == null) return const SizedBox.shrink();
                return _CurrentWeatherCard(
                  report: report,
                  onDetails: () => _openDetails(report),
                );
              },
            ),
          const SizedBox(height: 18),
          const Text(
            'Data cuaca disediakan oleh Open-Meteo.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black45, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) => const Card(
    elevation: 0,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Icon(Icons.wb_cloudy_outlined, size: 48, color: Color(0xFF2563EB)),
          SizedBox(height: 12),
          Text('Informasi cuaca akan tampil di sini.'),
          SizedBox(height: 4),
          Text(
            'Masukkan nama kota atau pilih lokasi perangkat.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    ),
  );
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) => const Card(
    child: Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 14),
          Text('Memuat data cuaca...'),
        ],
      ),
    ),
  );
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 42,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    ),
  );
}

class _CurrentWeatherCard extends StatelessWidget {
  final WeatherReport report;
  final VoidCallback onDetails;

  const _CurrentWeatherCard({required this.report, required this.onDetails});

  @override
  Widget build(BuildContext context) {
    final weather = report.current;
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2563EB), Color(0xFF38BDF8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.place_outlined, color: Colors.white),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    report.locationName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  _weatherIcon(weather.weatherCode),
                  color: Colors.white,
                  size: 52,
                ),
                const SizedBox(width: 14),
                Text(
                  '${weather.temperatureC.round()}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 58,
                    height: 1,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(width: 4),
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'C',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              weather.description,
              style: const TextStyle(color: Colors.white, fontSize: 17),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _WeatherMetric(
                    icon: Icons.water_drop_outlined,
                    label: 'Kelembapan',
                    value: '${weather.humidityPercent}%',
                  ),
                ),
                Expanded(
                  child: _WeatherMetric(
                    icon: Icons.air,
                    label: 'Angin',
                    value: '${weather.windKmh.round()} km/j',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: onDetails,
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Lihat detail prakiraan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _WeatherMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: Colors.white70, size: 20),
      const SizedBox(width: 7),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

IconData _weatherIcon(int code) {
  if (code == 0 || code == 1) return Icons.wb_sunny_outlined;
  if (code == 2 || code == 3 || code == 45 || code == 48) {
    return Icons.cloud_outlined;
  }
  if (code >= 95) return Icons.thunderstorm_outlined;
  if (code >= 51) return Icons.water_drop_outlined;
  return Icons.cloud_outlined;
}
