import 'package:flutter_test/flutter_test.dart';
import 'package:weather_now/models/location_model.dart';
import 'package:weather_now/models/weather_model.dart';

void main() {
  group('LocationModel', () {
    test('fromJson parses name, region, and coordinates', () {
      final model = LocationModel.fromJson({
        'name': 'Bandung',
        'admin1': 'Jawa Barat',
        'latitude': -6.91,
        'longitude': 107.61,
      });
      expect(model.name, 'Bandung');
      expect(model.admin1, 'Jawa Barat');
      expect(model.latitude, -6.91);
      expect(model.longitude, 107.61);
    });
  });

  group('WeatherModel', () {
    final sample = {
      'temperature_2m': 28.5,
      'relative_humidity_2m': 75,
      'apparent_temperature': 30,
      'is_day': 1,
      'precipitation': 0.2,
      'weather_code': 1,
      'wind_speed_10m': 12.3,
    };

    test('parses current weather data', () {
      final model = WeatherModel.fromJson(sample);
      expect(model.temperatureC, 28.5);
      expect(model.feelsLikeC, 30.0);
      expect(model.humidityPercent, 75);
      expect(model.windKmh, 12.3);
      expect(model.isDay, isTrue);
    });

    test('maps WMO weather codes to Indonesian descriptions', () {
      expect(weatherDescription(0), 'Cerah');
      expect(weatherDescription(61), 'Hujan');
      expect(weatherDescription(95), 'Badai petir');
    });
  });

  group('forecast models', () {
    test('parses an hourly forecast', () {
      final model = HourlyForecast.fromJson({
        'time': '2026-12-18T15:00',
        'temperature_2m': 27,
        'weather_code': 3,
        'precipitation_probability': 40,
      });
      expect(model.temperatureC, 27);
      expect(model.precipitationProbability, 40);
      expect(model.weatherCode, 3);
    });

    test('parses a daily forecast', () {
      final model = DailyForecast.fromJson({
        'time': '2026-12-18',
        'temperature_2m_min': 23,
        'temperature_2m_max': 31,
        'weather_code': 61,
        'precipitation_probability_max': 70,
      });
      expect(model.minimumC, 23);
      expect(model.maximumC, 31);
      expect(model.precipitationProbability, 70);
    });
  });
}
