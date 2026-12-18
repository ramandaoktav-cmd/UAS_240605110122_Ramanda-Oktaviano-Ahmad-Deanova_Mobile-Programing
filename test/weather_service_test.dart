import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:weather_now/services/weather_service.dart';

import 'weather_service_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  late MockClient mockClient;
  late WeatherService service;

  setUp(() {
    mockClient = MockClient();
    service = WeatherService(client: mockClient);
  });

  const geoResponse = '''
{"results":[{"name":"Jakarta","admin1":"DKI Jakarta","latitude":-6.21,"longitude":106.84}]}
''';

  const forecastResponse = '''
{
  "current":{"time":"2026-12-18T12:00","temperature_2m":30,"relative_humidity_2m":80,"apparent_temperature":32,"is_day":1,"precipitation":0,"weather_code":2,"wind_speed_10m":10},
  "hourly":{"time":["2026-12-18T12:00","2026-12-18T13:00","2026-12-18T14:00"],"temperature_2m":[30,31,30],"weather_code":[2,2,3],"precipitation_probability":[0,5,10]},
  "daily":{"time":["2026-12-18","2026-12-19"],"temperature_2m_min":[24,23],"temperature_2m_max":[31,30],"weather_code":[2,61],"precipitation_probability_max":[10,70]}
}
''';

  const emptyGeoResponse = '{"results":[]}';

  bool isGeoUri(Uri uri) => uri.host == 'geocoding-api.open-meteo.com';
  bool isForecastUri(Uri uri) => uri.host == 'api.open-meteo.com';

  test('fetchWeatherByCity parses current and forecast data', () async {
    when(mockClient.get(argThat(predicate<Uri>(isGeoUri))))
        .thenAnswer((_) async => http.Response(geoResponse, 200));
    when(mockClient.get(argThat(predicate<Uri>(isForecastUri))))
        .thenAnswer((_) async => http.Response(forecastResponse, 200));

    final result = await service.fetchWeatherByCity('Jakarta');

    expect(result.locationName, 'Jakarta, DKI Jakarta');
    expect(result.current.temperatureC, 30.0);
    expect(result.current.humidityPercent, 80);
    expect(result.hourly, hasLength(3));
    expect(result.daily, hasLength(2));
  });

  test('fetchWeatherByCity reports an unknown city', () async {
    when(mockClient.get(argThat(predicate<Uri>(isGeoUri))))
        .thenAnswer((_) async => http.Response(emptyGeoResponse, 200));

    await expectLater(
      () => service.fetchWeatherByCity('xyzxyzxyz'),
      throwsA(
        isA<Exception>().having(
          (error) => error.toString(),
          'message',
          contains('Kota tidak ditemukan'),
        ),
      ),
    );
  });

  test('fetchWeatherByCity reports a geocoding HTTP error', () async {
    when(mockClient.get(argThat(predicate<Uri>(isGeoUri))))
        .thenAnswer((_) async => http.Response('error', 500));

    await expectLater(
      () => service.fetchWeatherByCity('Jakarta'),
      throwsA(isA<Exception>()),
    );
  });

  test('fetchWeatherByCity reports a forecast HTTP error', () async {
    when(mockClient.get(argThat(predicate<Uri>(isGeoUri))))
        .thenAnswer((_) async => http.Response(geoResponse, 200));
    when(mockClient.get(argThat(predicate<Uri>(isForecastUri))))
        .thenAnswer((_) async => http.Response('error', 500));

    await expectLater(
      () => service.fetchWeatherByCity('Jakarta'),
      throwsA(isA<Exception>()),
    );
  });
}
