import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/location_model.dart';
import '../models/weather_model.dart';

class WeatherService {
  static const String _geocodingBase =
      'https://geocoding-api.open-meteo.com/v1/search';
  static const String _forecastBase = 'https://api.open-meteo.com/v1/forecast';

  final http.Client client;

  WeatherService({http.Client? client}) : client = client ?? http.Client();

  Future<WeatherReport> fetchWeatherByCity(String cityName) async {
    final uri = Uri.parse(_geocodingBase).replace(
      queryParameters: {
        'name': cityName.trim(),
        'count': '1',
        'language': 'id',
        'format': 'json',
      },
    );
    final data = await _getJson(uri, 'Gagal mencari nama kota. Coba lagi.');
    final results = data['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      throw Exception('Kota tidak ditemukan. Periksa ejaan nama kota.');
    }

    final location = LocationModel.fromJson(
      results.first as Map<String, dynamic>,
    );
    final label = [
      location.name,
      location.admin1,
    ].where((part) => part != null && part.isNotEmpty).join(', ');
    return _fetchForecast(
      latitude: location.latitude,
      longitude: location.longitude,
      locationName: label,
    );
  }

  Future<WeatherReport> fetchWeatherAtCoordinates({
    required double latitude,
    required double longitude,
  }) => _fetchForecast(
    latitude: latitude,
    longitude: longitude,
    locationName: 'Lokasi Saya',
  );

  Future<WeatherReport> _fetchForecast({
    required double latitude,
    required double longitude,
    required String locationName,
  }) async {
    final uri = Uri.parse(_forecastBase).replace(
      queryParameters: {
        'latitude': latitude.toStringAsFixed(5),
        'longitude': longitude.toStringAsFixed(5),
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m',
        'hourly': 'temperature_2m,weather_code,precipitation_probability',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'forecast_days': '5',
        'timezone': 'auto',
      },
    );
    final data = await _getJson(uri, 'Gagal mengambil prakiraan cuaca.');
    final currentData = data['current'] as Map<String, dynamic>?;
    final hourlyData = data['hourly'] as Map<String, dynamic>?;
    final dailyData = data['daily'] as Map<String, dynamic>?;
    if (currentData == null || hourlyData == null || dailyData == null) {
      throw Exception('Format data cuaca dari server tidak lengkap.');
    }

    final current = WeatherModel.fromJson(currentData);
    final hourlyTimes = hourlyData['time'] as List<dynamic>;
    final hourlyTemperatures = hourlyData['temperature_2m'] as List<dynamic>;
    final hourlyCodes = hourlyData['weather_code'] as List<dynamic>;
    final hourlyRain = hourlyData['precipitation_probability'] as List<dynamic>;
    final updatedAt = DateTime.parse(currentData['time'] as String);
    var startIndex = hourlyTimes.indexWhere(
      (value) => !DateTime.parse(value as String).isBefore(updatedAt),
    );
    if (startIndex < 0) startIndex = 0;
    final endIndex = (startIndex + 12).clamp(0, hourlyTimes.length);
    final hourly = <HourlyForecast>[];
    for (var i = startIndex; i < endIndex; i++) {
      hourly.add(
        HourlyForecast.fromJson({
          'time': hourlyTimes[i],
          'temperature_2m': hourlyTemperatures[i],
          'weather_code': hourlyCodes[i],
          'precipitation_probability': hourlyRain[i],
        }),
      );
    }

    final dailyTimes = dailyData['time'] as List<dynamic>;
    final dailyMin = dailyData['temperature_2m_min'] as List<dynamic>;
    final dailyMax = dailyData['temperature_2m_max'] as List<dynamic>;
    final dailyCodes = dailyData['weather_code'] as List<dynamic>;
    final dailyRain =
        dailyData['precipitation_probability_max'] as List<dynamic>;
    final daily = <DailyForecast>[];
    for (var i = 0; i < dailyTimes.length; i++) {
      daily.add(
        DailyForecast.fromJson({
          'time': dailyTimes[i],
          'temperature_2m_min': dailyMin[i],
          'temperature_2m_max': dailyMax[i],
          'weather_code': dailyCodes[i],
          'precipitation_probability_max': dailyRain[i],
        }),
      );
    }

    return WeatherReport(
      locationName: locationName,
      latitude: latitude,
      longitude: longitude,
      updatedAt: updatedAt,
      current: current,
      hourly: hourly,
      daily: daily,
    );
  }

  Future<Map<String, dynamic>> _getJson(Uri uri, String errorMessage) async {
    late final http.Response response;
    try {
      response = await client.get(uri).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama. Periksa internet lalu coba lagi.');
    } catch (_) {
      throw Exception('Tidak dapat terhubung. Periksa koneksi internet.');
    }

    if (response.statusCode != 200) throw Exception(errorMessage);
    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (decoded['error'] == true) throw Exception(errorMessage);
      return decoded;
    } on FormatException {
      throw Exception('Respons server tidak dapat dibaca. Coba lagi nanti.');
    }
  }
}
