class WeatherModel {
  final double temperatureC;
  final double feelsLikeC;
  final double windKmh;
  final double precipitationMm;
  final int humidityPercent;
  final int weatherCode;
  final bool isDay;

  const WeatherModel({
    required this.temperatureC,
    required this.feelsLikeC,
    required this.windKmh,
    required this.precipitationMm,
    required this.humidityPercent,
    required this.weatherCode,
    required this.isDay,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) => WeatherModel(
    temperatureC: (json['temperature_2m'] as num).toDouble(),
    feelsLikeC: (json['apparent_temperature'] as num).toDouble(),
    windKmh: (json['wind_speed_10m'] as num).toDouble(),
    precipitationMm: (json['precipitation'] as num).toDouble(),
    humidityPercent: (json['relative_humidity_2m'] as num).toInt(),
    weatherCode: (json['weather_code'] as num).toInt(),
    isDay: (json['is_day'] as num).toInt() == 1,
  );

  String get description => weatherDescription(weatherCode);
}

class HourlyForecast {
  final DateTime time;
  final double temperatureC;
  final int weatherCode;
  final int precipitationProbability;

  const HourlyForecast({
    required this.time,
    required this.temperatureC,
    required this.weatherCode,
    required this.precipitationProbability,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json) => HourlyForecast(
    time: DateTime.parse(json['time'] as String),
    temperatureC: (json['temperature_2m'] as num).toDouble(),
    weatherCode: (json['weather_code'] as num).toInt(),
    precipitationProbability:
        (json['precipitation_probability'] as num?)?.toInt() ?? 0,
  );
}

class DailyForecast {
  final DateTime date;
  final double minimumC;
  final double maximumC;
  final int weatherCode;
  final int precipitationProbability;

  const DailyForecast({
    required this.date,
    required this.minimumC,
    required this.maximumC,
    required this.weatherCode,
    required this.precipitationProbability,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) => DailyForecast(
    date: DateTime.parse(json['time'] as String),
    minimumC: (json['temperature_2m_min'] as num).toDouble(),
    maximumC: (json['temperature_2m_max'] as num).toDouble(),
    weatherCode: (json['weather_code'] as num).toInt(),
    precipitationProbability:
        (json['precipitation_probability_max'] as num?)?.toInt() ?? 0,
  );
}

class WeatherReport {
  final String locationName;
  final double latitude;
  final double longitude;
  final DateTime updatedAt;
  final WeatherModel current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  const WeatherReport({
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.updatedAt,
    required this.current,
    required this.hourly,
    required this.daily,
  });
}

String weatherDescription(int code) {
  if (code == 0) return 'Cerah';
  if (code == 1) return 'Cerah berawan';
  if (code == 2) return 'Berawan sebagian';
  if (code == 3) return 'Mendung';
  if (code == 45 || code == 48) return 'Berkabut';
  if (code >= 51 && code <= 57) return 'Gerimis';
  if (code >= 61 && code <= 67) return 'Hujan';
  if (code >= 71 && code <= 77) return 'Hujan salju';
  if (code >= 80 && code <= 82) return 'Hujan lokal';
  if (code >= 85 && code <= 86) return 'Hujan salju';
  if (code >= 95 && code <= 99) return 'Badai petir';
  return 'Kondisi tidak diketahui';
}
