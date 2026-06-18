import 'dart:async';
import '../models/stress_data.dart';

class MockHealthService {
  Stream<StressData> get stressStream async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 5));
      yield StressData.mock();
    }
  }
}