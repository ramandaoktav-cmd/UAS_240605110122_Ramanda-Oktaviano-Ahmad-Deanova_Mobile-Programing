import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_now/models/weather_model.dart';
import 'package:weather_now/screens/home_screen.dart';
import 'package:weather_now/services/weather_service.dart';

class FakeWeatherService extends WeatherService {
  final WeatherReport report;
  final Exception? error;
  int callCount = 0;

  FakeWeatherService({required this.report, this.error});

  @override
  Future<WeatherReport> fetchWeatherByCity(String cityName) {
    callCount++;
    if (error != null) return Future.error(error!);
    return Future.value(report);
  }
}

final sampleReport = WeatherReport(
  locationName: 'Jakarta, DKI Jakarta',
  latitude: -6.21,
  longitude: 106.84,
  updatedAt: DateTime(2026, 12, 18, 12),
  current: const WeatherModel(
    temperatureC: 30,
    feelsLikeC: 32,
    windKmh: 10,
    precipitationMm: 0,
    humidityPercent: 75,
    weatherCode: 0,
    isDay: true,
  ),
  hourly: [
    HourlyForecast(
      time: DateTime(2026, 12, 18, 12),
      temperatureC: 30,
      weatherCode: 0,
      precipitationProbability: 0,
    ),
  ],
  daily: [
    DailyForecast(
      date: DateTime(2026, 12, 18),
      minimumC: 24,
      maximumC: 31,
      weatherCode: 0,
      precipitationProbability: 10,
    ),
  ],
);

void main() {
  testWidgets('HomeScreen displays the title and weather search controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(service: FakeWeatherService(report: sampleReport)),
      ),
    );

    expect(find.text('WeatherNow'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Cari cuaca'), findsOneWidget);
    expect(find.text('Gunakan lokasi saya'), findsOneWidget);
  });

  testWidgets('search displays current weather and opens forecast details', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(service: FakeWeatherService(report: sampleReport)),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Jakarta');
    await tester.tap(find.text('Cari cuaca'));
    await tester.pumpAndSettle();

    expect(find.text('30°'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('Cerah'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('10 km/j'), findsOneWidget);

    await tester.ensureVisible(find.text('Lihat detail prakiraan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat detail prakiraan'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Prakiraan'), findsOneWidget);
    expect(find.text('Prakiraan 5 hari'), findsOneWidget);
    expect(find.text('Kelembapan'), findsOneWidget);
  });

  testWidgets('empty search does not request weather data', (tester) async {
    final service = FakeWeatherService(report: sampleReport);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(service: service)));

    await tester.tap(find.text('Cari cuaca'));
    await tester.pumpAndSettle();

    expect(service.callCount, 0);
    expect(find.text('Informasi cuaca akan tampil di sini.'), findsOneWidget);
  });
}
