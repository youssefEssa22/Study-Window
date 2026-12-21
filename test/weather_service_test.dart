import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:study_window/models/study_models.dart';
import 'package:study_window/services/weather_service.dart';

void main() {
  test('forecast parses typed future hours using city time', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'api.open-meteo.com');
      return http.Response(
        jsonEncode({
          'utc_offset_seconds': 7200,
          'hourly': {
            'time': [
              '2026-12-19T08:00',
              '2026-12-19T09:00',
              '2026-12-19T10:00',
            ],
            'temperature_2m': [20, 23, 25],
            'precipitation_probability': [0, 0, 20],
            'wind_speed_10m': [4, 4, 8],
            'weather_code': [0, 0, 2],
          },
        }),
        200,
      );
    });
    final forecast = await WeatherService(client)
        .forecast(StudyCity.alexandria, now: DateTime.utc(2026, 12, 19, 7, 30));
    expect(forecast.hours.length, 2);
    expect(forecast.bestHour!.label, '09:00');
    expect(forecast.bestHour!.comfort, 98);
    client.close();
  });

  test('city search parses results and handles empty responses', () async {
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode({
          if (request.url.queryParameters['name'] == 'Cairo')
            'results': [
              {
                'name': 'Cairo',
                'country': 'Egypt',
                'latitude': 30.04,
                'longitude': 31.23,
              },
            ],
        }),
        200,
      ),
    );
    final service = WeatherService(client);
    expect((await service.search('Cairo')).single.name, 'Cairo');
    expect(await service.search('zzzz'), isEmpty);
    client.close();
  });

  test('service reports non-success responses', () async {
    final client = MockClient((_) async => http.Response('Unavailable', 503));
    await expectLater(
      WeatherService(client).forecast(StudyCity.alexandria),
      throwsException,
    );
    client.close();
  });

  test('reports timeout separately', () async {
    final client = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return http.Response('{}', 200);
    });
    final service = WeatherService(
      client,
      timeout: const Duration(milliseconds: 5),
    );
    await expectLater(
      service.search('Cairo'),
      throwsA(
        isA<WeatherException>().having(
          (e) => e.failure,
          'failure',
          WeatherFailure.timeout,
        ),
      ),
    );
    client.close();
  });

  test('reports connection failures', () async {
    final client = MockClient(
      (request) async => throw http.ClientException('Offline', request.url),
    );
    await expectLater(
      WeatherService(client).search('Cairo'),
      throwsA(
        isA<WeatherException>().having(
          (e) => e.failure,
          'failure',
          WeatherFailure.offline,
        ),
      ),
    );
    client.close();
  });

  test('reports malformed and empty forecasts', () async {
    final invalid = MockClient((_) async => http.Response('not json', 200));
    await expectLater(
      WeatherService(invalid).forecast(StudyCity.alexandria),
      throwsA(
        isA<WeatherException>().having(
          (e) => e.failure,
          'failure',
          WeatherFailure.invalidResponse,
        ),
      ),
    );
    invalid.close();
    final empty = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'utc_offset_seconds': 0,
          'hourly': {
            'time': [],
            'temperature_2m': [],
            'precipitation_probability': [],
            'wind_speed_10m': [],
            'weather_code': [],
          },
        }),
        200,
      ),
    );
    await expectLater(
      WeatherService(empty).forecast(StudyCity.alexandria),
      throwsA(
        isA<WeatherException>().having(
          (e) => e.failure,
          'failure',
          WeatherFailure.empty,
        ),
      ),
    );
    empty.close();
  });
}
