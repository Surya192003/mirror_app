// lib/models/stress_data.dart
import 'dart:math';

class StressData {
  final double hrv;
  final double gsr;
  final double temp;
  final int movement;
  final double? latitude;
  final double? longitude;
  final bool isRealData; // true if from sensor, false if mock

  StressData({
    required this.hrv,
    required this.gsr,
    required this.temp,
    required this.movement,
    this.latitude,
    this.longitude,
    this.isRealData = false,
  });

  factory StressData.mock() {
    final rand = Random();
    return StressData(
      hrv: 35.0 + rand.nextInt(40),
      gsr: 1.5 + rand.nextDouble() * 2,
      temp: 36.1 + rand.nextDouble() * 1.5,
      movement: rand.nextInt(250),
      latitude: 37.7 + rand.nextDouble() * 0.1,
      longitude: -122.4 + rand.nextDouble() * 0.1,
      isRealData: false,
    );
  }
}