import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_now/models/weather_model.dart';
import 'package:weather_now/screens/home_screen.dart';
import 'package:weather_now/services/weather_service.dart';

class _FixtureWeatherService extends WeatherService {
  @override
  Future<WeatherReport> fetchWeatherByCity(String cityName) async =>
      _fixtureReport;
}

final _fixtureReport = WeatherReport(
  locationName: 'Malang, Jawa Timur',
  latitude: -7.98,
  longitude: 112.63,
  updatedAt: DateTime(2026, 12, 18, 9),
  current: const WeatherModel(
    temperatureC: 25,
    feelsLikeC: 26,
    windKmh: 8.4,
    precipitationMm: 0,
    humidityPercent: 72,
    weatherCode: 2,
    isDay: true,
  ),
  hourly: List<HourlyForecast>.generate(
    12,
    (index) => HourlyForecast(
      time: DateTime(2026, 12, 18, 9 + index),
      temperatureC: 25 + (index / 4),
      weatherCode: index > 5 ? 61 : 2,
      precipitationProbability: index > 5 ? 45 : 10,
    ),
  ),
  daily: List<DailyForecast>.generate(
    5,
    (index) => DailyForecast(
      date: DateTime(2026, 12, 18 + index),
      minimumC: 20 + (index % 2),
      maximumC: 27 + (index % 3),
      weatherCode: index == 2 ? 61 : 2,
      precipitationProbability: index == 2 ? 70 : 20,
    ),
  ),
);

void main() {
  final theme = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
    fontFamily: 'WeatherNowReportFont',
    useMaterial3: true,
  );

  setUpAll(() async {
    final iconFont = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(iconFont))).load();

    final systemFont = await File(r'C:\Windows\Fonts\segoeui.ttf')
        .readAsBytes();
    await (FontLoader(
      'WeatherNowReportFont',
    )..addFont(Future.value(ByteData.sublistView(systemFont)))).load();
  });

  Future<void> usePhoneViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> openDetailsFromHome(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: HomeScreen(service: _FixtureWeatherService()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Malang');
    await tester.tap(find.text('Cari cuaca'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Lihat detail prakiraan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat detail prakiraan'));
    await tester.pumpAndSettle();
  }

  testWidgets('captures the running home screen with weather results', (
    tester,
  ) async {
    await usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: HomeScreen(service: _FixtureWeatherService()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Malang');
    await tester.tap(find.text('Cari cuaca'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/uas-01-beranda-hasil-run.png'),
    );
  });

  testWidgets('captures the running hourly forecast detail screen from home', (
    tester,
  ) async {
    await usePhoneViewport(tester);
    await openDetailsFromHome(tester);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/uas-02-detail-per-jam.png'),
    );
  });

  testWidgets('captures the lower part of the daily forecast details', (
    tester,
  ) async {
    await usePhoneViewport(tester);
    await openDetailsFromHome(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -980));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/uas-03-detail-harian.png'),
    );
  });
}
