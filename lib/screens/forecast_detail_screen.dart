import 'package:flutter/material.dart';

import '../models/weather_model.dart';

class ForecastDetailScreen extends StatelessWidget {
  final WeatherReport report;

  const ForecastDetailScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Prakiraan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(report.locationName, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'Diperbarui ${_clock(report.updatedAt)} • '
            '${report.latitude.toStringAsFixed(2)}, '
            '${report.longitude.toStringAsFixed(2)}',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54),
          ),
          const SizedBox(height: 20),
          Text('Per jam', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          if (report.hourly.isEmpty)
            const Text('Data prakiraan per jam belum tersedia.')
          else
            SizedBox(
              height: 164,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: report.hourly.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) => _HourlyCard(
                  forecast: report.hourly[index],
                  isFirst: index == 0,
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text('Prakiraan 5 hari', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          ...report.daily.map((forecast) => _DailyCard(forecast: forecast)),
          const SizedBox(height: 24),
          Text('Kondisi saat ini', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.thermostat,
                    label: 'Terasa seperti',
                    value: '${report.current.feelsLikeC.round()}°C',
                  ),
                  _DetailRow(
                    icon: Icons.water_drop_outlined,
                    label: 'Kelembapan',
                    value: '${report.current.humidityPercent}%',
                  ),
                  _DetailRow(
                    icon: Icons.air,
                    label: 'Kecepatan angin',
                    value: '${report.current.windKmh.toStringAsFixed(1)} km/j',
                  ),
                  _DetailRow(
                    icon: Icons.umbrella_outlined,
                    label: 'Curah hujan saat ini',
                    value:
                        '${report.current.precipitationMm.toStringAsFixed(1)} mm',
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Prakiraan bersumber dari Open-Meteo. Data dapat berubah mengikuti pembaruan model cuaca.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _HourlyCard extends StatelessWidget {
  final HourlyForecast forecast;
  final bool isFirst;

  const _HourlyCard({required this.forecast, required this.isFirst});

  @override
  Widget build(BuildContext context) => Container(
    width: 104,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: isFirst ? const Color(0xFFDBEAFE) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFE4EAF2)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(isFirst ? 'Sekarang' : _clock(forecast.time)),
        Icon(
          _weatherIcon(forecast.weatherCode),
          color: const Color(0xFF2563EB),
        ),
        Text(
          '${forecast.temperatureC.round()}°',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(
          'Hujan ${forecast.precipitationProbability}%',
          maxLines: 1,
          softWrap: false,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    ),
  );
}

class _DailyCard extends StatelessWidget {
  final DailyForecast forecast;

  const _DailyCard({required this.forecast});

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          SizedBox(width: 74, child: Text(_weekday(forecast.date))),
          Icon(
            _weatherIcon(forecast.weatherCode),
            color: const Color(0xFF2563EB),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(weatherDescription(forecast.weatherCode))),
          Text('${forecast.minimumC.round()}°'),
          const SizedBox(width: 10),
          Text(
            '${forecast.maximumC.round()}°',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  );
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xFF2563EB)),
        const SizedBox(width: 12),
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

String _clock(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

String _weekday(DateTime value) {
  const names = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  final now = DateTime.now();
  if (value.year == now.year &&
      value.month == now.month &&
      value.day == now.day) {
    return 'Hari ini';
  }
  return names[value.weekday - 1];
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
