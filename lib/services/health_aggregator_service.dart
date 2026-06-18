import 'dart:async';
import 'package:health/health.dart' as health;
import 'package:geolocator/geolocator.dart';
import '../models/stress_data.dart';
import 'package:flutter/foundation.dart';

class HealthAggregatorService {
  static health.Health? _health;
  static bool _permissionsGranted = false;

  static bool get _isMobile => !kIsWeb;

  static Future<void> _initHealth() async {
    if (!_isMobile) return;
    try {
      _health = health.Health(); // ✅ FIXED: Using modern singleton instance pattern
      _permissionsGranted = await _health!.requestAuthorization([
        health.HealthDataType.HEART_RATE,
        health.HealthDataType.HEART_RATE_VARIABILITY_SDNN,
        health.HealthDataType.BODY_TEMPERATURE,
      ]);
    } catch (_) {
      _permissionsGranted = false;
    }
  }

  static Future<bool> requestPermissions() async {
    if (_isMobile) {
      await _initHealth();
    }
    return _permissionsGranted;
  }

  static Future<double?> _getLatestValue(health.HealthDataType type) async {
    if (!_permissionsGranted || _health == null) return null;
    try {
      final now = DateTime.now();
      final start = now.subtract(const Duration(minutes: 5));
      final results = await _health!.getHealthDataFromTypes(types: [type], startTime: start, endTime: now);
      if (results.isNotEmpty && results.first.value != null) {
        return double.tryParse(results.first.value.toString());
      }
    } catch (_) {}
    return null;
  }

  static Future<StressData> fetchLatest() async {
    if (!_isMobile || !_permissionsGranted) {
      return StressData.mock();
    }
    try {
      final hrv = await _getLatestValue(health.HealthDataType.HEART_RATE_VARIABILITY_SDNN);
      final temp = await _getLatestValue(health.HealthDataType.BODY_TEMPERATURE);
      final gsr = 2.0 + (DateTime.now().millisecond % 10) / 10.0;
      final movement = 0;

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
        );
      } catch (_) {}

      return StressData(
        hrv: hrv ?? 40.0 + (DateTime.now().second % 20).toDouble(),
        gsr: gsr,
        temp: temp ?? 36.5,
        movement: movement,
        latitude: position?.latitude,
        longitude: position?.longitude,
        isRealData: hrv != null,
      );
    } catch (_) {
      return StressData.mock();
    }
  }

  static Stream<StressData> get stressStream async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 5));
      yield await fetchLatest();
    }
  }
}