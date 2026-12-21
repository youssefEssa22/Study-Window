import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/open_meteo_models.dart';
import '../models/study_models.dart';

enum WeatherFailure { timeout, offline, unavailable, invalidResponse, empty }

class WeatherException implements Exception {
  const WeatherException(this.failure);
  final WeatherFailure failure;

  String get message => switch (failure) {
    WeatherFailure.timeout => 'The weather request timed out. Please retry.',
    WeatherFailure.offline =>
      'Could not connect. Check your internet connection and retry.',
    WeatherFailure.unavailable =>
      'The weather service is unavailable. Please retry.',
    WeatherFailure.invalidResponse =>
      'The weather service returned unexpected data. Please retry.',
    WeatherFailure.empty =>
      'No forecast data is available for this city. Please retry.',
  };

  @override
  String toString() => message;
}

class WeatherService {
  WeatherService(this.client, {this.timeout = const Duration(seconds: 12)});
  final http.Client client;
  final Duration timeout;

  Future<Map<String, dynamic>> _get(Uri uri) async {
    try {
      final response = await client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw const WeatherException(WeatherFailure.unavailable);
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected an object');
      }
      return decoded;
    } on TimeoutException {
      throw const WeatherException(WeatherFailure.timeout);
    } on http.ClientException {
      throw const WeatherException(WeatherFailure.offline);
    } on FormatException {
      throw const WeatherException(WeatherFailure.invalidResponse);
    }
  }

  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on FormatException {
      throw const WeatherException(WeatherFailure.invalidResponse);
    } on TypeError {
      throw const WeatherException(WeatherFailure.invalidResponse);
    }
  }

  Future<List<StudyCity>> search(String query) async {
    if (query.trim().length < 2) return [];
    final data = await _get(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': query.trim(),
        'count': '8',
        'language': 'en',
        'format': 'json',
      }),
    );
    return _parse(() => CitySearchResponse.fromJson(data).cities);
  }

  Future<CityForecast> forecast(StudyCity city, {DateTime? now}) async {
    final data = await _get(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': '${city.latitude}',
        'longitude': '${city.longitude}',
        'hourly': 'temperature_2m,precipitation_probability,wind_speed_10m,weather_code',
        'timezone': 'auto',
        'forecast_days': '3',
      }),
    );
    final forecast = _parse(
      () =>
          ForecastResponse.fromJson(data).forCity(city, now ?? DateTime.now()),
    );
    if (forecast.hours.isEmpty) {
      throw const WeatherException(WeatherFailure.empty);
    }
    return forecast;
  }

  void dispose() => client.close();
}
