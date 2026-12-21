import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_window/models/study_models.dart';
import 'package:study_window/services/plan_service.dart';
import 'package:study_window/services/study_controller.dart';
import 'package:study_window/services/weather_service.dart';

class ControlledWeather extends WeatherService {
  ControlledWeather() : super(MockClient((_) async => http.Response('', 503)));
  final pending = <String, Completer<CityForecast>>{};
  @override
  Future<CityForecast> forecast(StudyCity city, {DateTime? now}) {
    final completer = Completer<CityForecast>();
    pending[city.key] = completer;
    return completer.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const city = StudyCity.alexandria;
  final hour = StudyHour(DateTime.utc(2026, 12, 19, 10), 23, 0, 4, 0);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('local sessions persist and can be removed', () async {
    final store = PlanService();
    final state = StudyController(ControlledWeather(), store);
    await state.save('Library', hour);
    expect(state.plans.single.title, 'Library');
    final restored = await store.loadLocal();
    expect(restored.single.hour.comfort, hour.comfort);
    await state.remove(restored.single);
    expect(await store.loadLocal(), isEmpty);
    state.dispose();
  });

  test('offline forecast shows an error and retry recovers', () async {
    final weather = ControlledWeather();
    final state = StudyController(weather, PlanService());
    final failed = state.refresh(city);
    weather.pending[city.key]!.completeError(Exception('offline'));
    await failed;
    expect(state.error, isNotNull);
    expect(state.loading, isFalse);
    final retry = state.refresh(city);
    weather.pending[city.key]!.complete(CityForecast(city, [hour]));
    await retry;
    expect(state.error, isNull);
    expect(state.forecast!.hours.single, hour);
    state.dispose();
  });

  test('a late response cannot replace the selected city', () async {
    const cairo = StudyCity('Cairo', 'Egypt', 30.04, 31.23);
    final weather = ControlledWeather();
    final state = StudyController(weather, PlanService());
    final first = state.refresh(city);
    final second = state.refresh(cairo);
    weather.pending[cairo.key]!.complete(CityForecast(cairo, [hour]));
    await second;
    weather.pending[city.key]!.complete(CityForecast(city, [hour]));
    await first;
    expect(state.forecast!.city.name, 'Cairo');
    state.dispose();
  });
}
