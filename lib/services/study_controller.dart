import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/study_models.dart';
import 'plan_service.dart';
import 'weather_service.dart';

class StudyController extends ChangeNotifier {
  StudyController(this.weather, this.store);
  final WeatherService weather;
  final PlanService store;
  StudyCity city = StudyCity.alexandria;
  CityForecast? forecast;
  List<StudyPlan> plans = [];
  User? user;
  bool loading = false;
  String? error;
  String? syncError;
  StreamSubscription<User?>? _auth;
  StreamSubscription<List<StudyPlan>>? _cloud;
  int _request = 0;
  int _account = 0;
  bool _disposed = false;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> start() async {
    plans = await store.loadLocal();
    _auth = store.authChanges.listen(_onUser);
    _notify();
    await refresh(city);
  }

  Future<void> _onUser(User? next) async {
    final generation = ++_account;
    await _cloud?.cancel();
    user = next;
    syncError = null;
    if (next == null) {
      final local = await store.loadLocal();
      if (generation != _account) return;
      plans = local;
      _notify();
      return;
    }
    // Local plans are offered to the signed-in account only through explicit saves.
    plans = [];
    _notify();
    try {
      _cloud = store.watchCloud().listen(
        (items) {
          if (generation != _account) return;
          plans = items;
          syncError = null;
          _notify();
        },
        onError: (Object _) {
          syncError =
              'Cloud sync is unavailable. Check your connection and try again.';
          _notify();
        },
      );
    } catch (_) {
      syncError = 'Cloud sync could not start.';
      _notify();
    }
  }

  Future<void> refresh(StudyCity selected) async {
    final request = ++_request;
    city = selected;
    forecast = null;
    loading = true;
    error = null;
    _notify();
    try {
      final result = await weather.forecast(selected);
      if (request == _request) forecast = result;
    } catch (e) {
      if (request == _request) {
        error = e is WeatherException
            ? e.message
            : 'Forecast unavailable. Please retry.';
      }
    } finally {
      if (request == _request) {
        loading = false;
        _notify();
      }
    }
  }

  Future<void> save(String title, StudyHour hour) async {
    final plan = StudyPlan(
      DateTime.now().microsecondsSinceEpoch.toString(),
      title,
      city,
      hour,
    );
    if (user != null) {
      await store.putCloud(plan);
    } else {
      final updated = [...plans, plan];
      await store.saveLocal(updated);
      plans = updated;
      _notify();
    }
  }

  Future<void> remove(StudyPlan plan) async {
    if (user != null) {
      await store.deleteCloud(plan.id);
    } else {
      final updated = plans.where((p) => p.id != plan.id).toList();
      await store.saveLocal(updated);
      plans = updated;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _auth?.cancel();
    _cloud?.cancel();
    weather.dispose();
    super.dispose();
  }
}
